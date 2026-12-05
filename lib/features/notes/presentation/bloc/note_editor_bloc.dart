import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../settings/domain/repositories/settings_repository.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/notes_repository.dart';
import 'note_editor_event.dart';
import 'note_editor_state.dart';

/// Edits one note.
///
/// Content is written shortly after typing stops, so leaving the screen does
/// not lose text. [saveNow] flushes immediately and is what the page calls on
/// back, before the route pops.
class NoteEditorBloc extends Bloc<NoteEditorEvent, NoteEditorState> {
  NoteEditorBloc({
    required NotesRepository notes,
    required SettingsRepository settings,
    Uuid? uuid,
    Duration saveDebounce = const Duration(milliseconds: 400),
  }) : _notes = notes,
       _settings = settings,
       _uuid = uuid ?? const Uuid(),
       _saveDebounce = saveDebounce,
       super(const NoteEditorState()) {
    on<NoteEditorStarted>(_onStarted);
    on<NoteEditorTitleChanged>(_onTitleChanged);
    on<NoteEditorBodyChanged>(_onBodyChanged);
    on<NoteEditorCategoryChanged>(_onCategoryChanged);
    on<NoteEditorUnlockRequested>(_onUnlockRequested);
    on<NoteEditorLockEnabled>(_onLockEnabled);
    on<NoteEditorLockDisabled>(_onLockDisabled);
    on<NoteEditorDeleted>(_onDeleted);
    on<NoteEditorSaveRequested>(_onSaveRequested);
  }

  final NotesRepository _notes;
  final SettingsRepository _settings;
  final Uuid _uuid;
  final Duration _saveDebounce;

  Timer? _saveTimer;
  Completer<void>? _pendingSave;

  Future<void> _onStarted(NoteEditorStarted event, Emitter<NoteEditorState> emit) async {
    final settings = await _settings.read();

    if (event.noteId == null) {
      final now = DateTime.now().toUtc();
      emit(
        NoteEditorState(
          status: NoteEditorStatus.ready,
          note: Note(id: _uuid.v4(), title: '', body: '', createdAt: now, updatedAt: now),
          isNew: true,
          hasPin: settings.hasPin,
        ),
      );
      return;
    }

    final note = await _notes.findById(event.noteId!);
    if (note == null) {
      emit(
        NoteEditorState(
          status: NoteEditorStatus.failure,
          errorMessage: 'Note not found',
          hasPin: settings.hasPin,
        ),
      );
      return;
    }

    emit(
      NoteEditorState(
        status: NoteEditorStatus.ready,
        note: note,
        title: note.title,
        body: note.body,
        categoryId: note.categoryId,
        isRevealed: !note.isLocked,
        hasPin: settings.hasPin,
      ),
    );
  }

  void _onTitleChanged(NoteEditorTitleChanged event, Emitter<NoteEditorState> emit) {
    emit(state.copyWith(title: event.title));
    _scheduleSave();
  }

  void _onBodyChanged(NoteEditorBodyChanged event, Emitter<NoteEditorState> emit) {
    emit(state.copyWith(body: event.body));
    _scheduleSave();
  }

  void _onCategoryChanged(NoteEditorCategoryChanged event, Emitter<NoteEditorState> emit) {
    emit(
      event.categoryId == null
          ? state.copyWith(clearCategory: true)
          : state.copyWith(categoryId: event.categoryId),
    );
    _scheduleSave();
  }

  Future<void> _onUnlockRequested(
    NoteEditorUnlockRequested event,
    Emitter<NoteEditorState> emit,
  ) async {
    final accepted = await _settings.verifyPin(event.pin);
    emit(
      accepted
          ? state.copyWith(isRevealed: true, pinRejected: false)
          : state.copyWith(pinRejected: true),
    );
  }

  Future<void> _onLockEnabled(NoteEditorLockEnabled event, Emitter<NoteEditorState> emit) async {
    final note = state.note;
    if (note == null) return;
    final locked = note.copyWith(isLocked: true, updatedAt: DateTime.now().toUtc());
    await _notes.save(locked);
    // The note stays visible for this session: the user just locked it.
    emit(state.copyWith(note: locked, isRevealed: true, isNew: false));
  }

  Future<void> _onLockDisabled(
    NoteEditorLockDisabled event,
    Emitter<NoteEditorState> emit,
  ) async {
    final note = state.note;
    if (note == null) return;
    if (!await _settings.verifyPin(event.pin)) {
      emit(state.copyWith(pinRejected: true));
      return;
    }
    final unlocked = note.copyWith(isLocked: false, updatedAt: DateTime.now().toUtc());
    await _notes.save(unlocked);
    emit(state.copyWith(note: unlocked, isRevealed: true, pinRejected: false));
  }

  Future<void> _onDeleted(NoteEditorDeleted event, Emitter<NoteEditorState> emit) async {
    final note = state.note;
    if (note == null) return;
    _saveTimer?.cancel();
    if (!state.isNew) {
      await _notes.delete(note.id);
    }
    emit(state.copyWith(isDeleted: true));
  }

  Future<void> _onSaveRequested(
    NoteEditorSaveRequested event,
    Emitter<NoteEditorState> emit,
  ) async {
    final note = state.note;
    if (note != null && state.isRevealed) {
      final title = state.title.trim();
      final body = state.body;
      final shouldPersist = !state.isNew || title.isNotEmpty || body.trim().isNotEmpty;

      if (shouldPersist) {
        final updated = note.copyWith(
          title: title,
          body: body,
          categoryId: state.categoryId,
          removeCategory: state.categoryId == null,
          updatedAt: DateTime.now().toUtc(),
          isDirty: true,
        );
        await _notes.save(updated);
        emit(state.copyWith(note: updated, isNew: false));
      }
    }
    _pendingSave?.complete();
    _pendingSave = null;
  }

  /// Writes pending text right away and completes when the write is done.
  Future<void> saveNow() {
    _saveTimer?.cancel();
    if (isClosed) return Future<void>.value();
    final completer = Completer<void>();
    _pendingSave = completer;
    add(const NoteEditorSaveRequested());
    return completer.future;
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(_saveDebounce, () {
      if (!isClosed) unawaited(saveNow());
    });
  }

  @override
  Future<void> close() {
    _saveTimer?.cancel();
    _pendingSave?.complete();
    return super.close();
  }
}
