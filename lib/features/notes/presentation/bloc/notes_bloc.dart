import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/note.dart';
import '../../domain/repositories/notes_repository.dart';
import 'notes_event.dart';
import 'notes_state.dart';

/// Owns the notes list: the live query, the search text and the category
/// filter. Typing restarts the query after a short debounce instead of hitting
/// SQLite on every keystroke.
class NotesBloc extends Bloc<NotesEvent, NotesState> {
  NotesBloc({
    required NotesRepository repository,
    Duration searchDebounce = const Duration(milliseconds: 250),
  }) : _repository = repository,
       _searchDebounce = searchDebounce,
       super(const NotesState()) {
    on<NotesSubscriptionRequested>(_onSubscriptionRequested);
    on<NotesSearchChanged>(_onSearchChanged);
    on<NotesCategoryFilterChanged>(_onCategoryFilterChanged);
    on<NotePinned>(_onPinned);
    on<NoteDeleted>(_onDeleted);
    on<NotesStreamUpdated>(_onStreamUpdated);
    on<NotesStreamFailed>(_onStreamFailed);
  }

  final NotesRepository _repository;
  final Duration _searchDebounce;

  StreamSubscription<List<Note>>? _subscription;
  Timer? _debounce;

  void _onSubscriptionRequested(
    NotesSubscriptionRequested event,
    Emitter<NotesState> emit,
  ) {
    _subscribe(emit);
  }

  void _onSearchChanged(NotesSearchChanged event, Emitter<NotesState> emit) {
    emit(state.copyWith(query: event.query));
    _debounce?.cancel();
    _debounce = Timer(_searchDebounce, () {
      if (!isClosed) add(const NotesSubscriptionRequested());
    });
  }

  void _onCategoryFilterChanged(
    NotesCategoryFilterChanged event,
    Emitter<NotesState> emit,
  ) {
    emit(
      event.categoryId == null
          ? state.copyWith(clearCategory: true)
          : state.copyWith(categoryId: event.categoryId),
    );
    _subscribe(emit);
  }

  Future<void> _onPinned(NotePinned event, Emitter<NotesState> emit) async {
    await _repository.setPinned(event.id, isPinned: event.isPinned);
  }

  Future<void> _onDeleted(NoteDeleted event, Emitter<NotesState> emit) async {
    await _repository.delete(event.id);
  }

  void _onStreamUpdated(NotesStreamUpdated event, Emitter<NotesState> emit) {
    emit(
      state.copyWith(
        status: NotesStatus.ready,
        notes: event.notes.cast<Note>(),
      ),
    );
  }

  void _onStreamFailed(NotesStreamFailed event, Emitter<NotesState> emit) {
    emit(state.copyWith(status: NotesStatus.failure, errorMessage: event.message));
  }

  void _subscribe(Emitter<NotesState> emit) {
    _subscription?.cancel();
    _subscription = _repository
        .watchNotes(query: state.query, categoryId: state.categoryId)
        .listen(
          (notes) {
            if (!isClosed) add(NotesStreamUpdated(notes));
          },
          onError: (Object error) {
            if (!isClosed) add(NotesStreamFailed(error.toString()));
          },
        );
  }

  @override
  Future<void> close() async {
    _debounce?.cancel();
    await _subscription?.cancel();
    return super.close();
  }
}
