import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/core/database/app_database.dart';
import 'package:notes_app/features/notes/data/datasources/notes_local_data_source.dart';
import 'package:notes_app/features/notes/data/repositories/notes_repository_impl.dart';
import 'package:notes_app/features/notes/domain/entities/note.dart';
import 'package:notes_app/features/notes/domain/repositories/notes_repository.dart';
import 'package:notes_app/features/notes/presentation/bloc/note_editor_bloc.dart';
import 'package:notes_app/features/notes/presentation/bloc/note_editor_event.dart';
import 'package:notes_app/features/notes/presentation/bloc/note_editor_state.dart';
import 'package:notes_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:notes_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:notes_app/features/settings/domain/repositories/settings_repository.dart';

import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase database;
  late NotesRepository notes;
  late SettingsRepository settings;

  NoteEditorBloc buildBloc() => NoteEditorBloc(
    notes: notes,
    settings: settings,
    saveDebounce: const Duration(milliseconds: 10),
  );

  Future<NoteEditorState> started(NoteEditorBloc bloc, String? noteId) async {
    bloc.add(NoteEditorStarted(noteId));
    return bloc.stream.firstWhere((state) => state.status != NoteEditorStatus.loading);
  }

  setUp(() {
    database = createTestDatabase();
    notes = NotesRepositoryImpl(local: NotesLocalDataSource(database.notesDao));
    settings = SettingsRepositoryImpl(local: SettingsLocalDataSource(database.settingsDao));
  });

  tearDown(() => database.close());

  test('a blank new note is ready and not yet stored', () async {
    final bloc = buildBloc();
    final state = await started(bloc, null);

    expect(state.status, NoteEditorStatus.ready);
    expect(state.isNew, isTrue);
    expect(state.title, isEmpty);
    expect(await notes.watchNotes().first, isEmpty);

    await bloc.close();
  });

  test('an empty new note is never written', () async {
    final bloc = buildBloc();
    await started(bloc, null);

    await bloc.saveNow();

    expect(await notes.watchNotes().first, isEmpty);
    await bloc.close();
  });

  test('typing then saving persists the note', () async {
    final bloc = buildBloc();
    await started(bloc, null);

    bloc.add(const NoteEditorTitleChanged('Shopping'));
    bloc.add(const NoteEditorBodyChanged('bread, milk'));
    await pumpEventQueue();
    await bloc.saveNow();

    final stored = await notes.watchNotes().first;
    expect(stored, hasLength(1));
    expect(stored.single.title, 'Shopping');
    expect(stored.single.body, 'bread, milk');

    await bloc.close();
  });

  test('an existing note is loaded with its content', () async {
    await notes.save(
      Note(
        id: 'note-1',
        title: 'Existing',
        body: 'Text',
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
      ),
    );

    final bloc = buildBloc();
    final state = await started(bloc, 'note-1');

    expect(state.title, 'Existing');
    expect(state.isNew, isFalse);
    expect(state.isRevealed, isTrue);

    await bloc.close();
  });

  test('a locked note stays hidden until the right PIN is entered', () async {
    await settings.setPin('1234');
    await notes.save(
      Note(
        id: 'note-1',
        title: 'Secret',
        body: 'Hidden',
        isLocked: true,
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
      ),
    );

    final bloc = buildBloc();
    final state = await started(bloc, 'note-1');
    expect(state.isRevealed, isFalse);
    expect(state.hasPin, isTrue);

    bloc.add(const NoteEditorUnlockRequested('0000'));
    final rejected = await bloc.stream.firstWhere(
      (state) => state.pinRejected,
    );
    expect(rejected.isRevealed, isFalse);

    bloc.add(const NoteEditorUnlockRequested('1234'));
    final unlocked = await bloc.stream.firstWhere((state) => state.isRevealed);
    expect(unlocked.isRevealed, isTrue);

    await bloc.close();
  });

  test('locking and unlocking updates the stored note', () async {
    await settings.setPin('1234');
    await notes.save(
      Note(
        id: 'note-1',
        title: 'Note',
        body: '',
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
      ),
    );

    final bloc = buildBloc();
    await started(bloc, 'note-1');

    bloc.add(const NoteEditorLockEnabled());
    await pumpEventQueue();
    expect((await notes.findById('note-1'))!.isLocked, isTrue);

    bloc.add(const NoteEditorLockDisabled('9999'));
    await pumpEventQueue();
    expect((await notes.findById('note-1'))!.isLocked, isTrue, reason: 'wrong PIN');

    bloc.add(const NoteEditorLockDisabled('1234'));
    await pumpEventQueue();
    expect((await notes.findById('note-1'))!.isLocked, isFalse);

    await bloc.close();
  });

  test('deleting leaves a tombstone and flags the state', () async {
    await notes.save(
      Note(
        id: 'note-1',
        title: 'Note',
        body: '',
        createdAt: DateTime.utc(2026, 1, 1),
        updatedAt: DateTime.utc(2026, 1, 1),
      ),
    );

    final bloc = buildBloc();
    await started(bloc, 'note-1');

    bloc.add(const NoteEditorDeleted());
    final deleted = await bloc.stream.firstWhere((state) => state.isDeleted);
    expect(deleted.isDeleted, isTrue);

    expect(await notes.watchNotes().first, isEmpty);
    expect((await notes.findById('note-1'))!.isDeleted, isTrue);

    await bloc.close();
  });
}
