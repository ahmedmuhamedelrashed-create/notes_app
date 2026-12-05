import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notes_app/features/notes/domain/entities/note.dart';
import 'package:notes_app/features/notes/domain/repositories/notes_repository.dart';
import 'package:notes_app/features/notes/presentation/bloc/notes_bloc.dart';
import 'package:notes_app/features/notes/presentation/bloc/notes_event.dart';
import 'package:notes_app/features/notes/presentation/bloc/notes_state.dart';

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockNotesRepository repository;
  late Note note;

  setUp(() {
    repository = MockNotesRepository();
    note = Note(
      id: 'note-1',
      title: 'Groceries',
      body: 'milk',
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    );
  });

  void stubStream(List<Note> notes) {
    when(
      () => repository.watchNotes(
        query: any(named: 'query'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer((_) => Stream.value(notes));
  }

  NotesBloc buildBloc() => NotesBloc(repository: repository, searchDebounce: Duration.zero);

  blocTest<NotesBloc, NotesState>(
    'emits the notes from the repository stream',
    setUp: () => stubStream([note]),
    build: buildBloc,
    act: (bloc) => bloc.add(const NotesSubscriptionRequested()),
    wait: const Duration(milliseconds: 20),
    expect: () => [
      isA<NotesState>()
          .having((state) => state.status, 'status', NotesStatus.ready)
          .having((state) => state.notes, 'notes', [note]),
    ],
  );

  blocTest<NotesBloc, NotesState>(
    'requeries with the typed search text',
    setUp: () => stubStream([note]),
    build: buildBloc,
    act: (bloc) => bloc.add(const NotesSearchChanged('meet')),
    wait: const Duration(milliseconds: 50),
    verify: (_) {
      verify(() => repository.watchNotes(query: 'meet', categoryId: null)).called(1);
    },
  );

  blocTest<NotesBloc, NotesState>(
    'requeries with the selected category',
    setUp: () => stubStream([note]),
    build: buildBloc,
    act: (bloc) => bloc.add(const NotesCategoryFilterChanged('cat_work')),
    wait: const Duration(milliseconds: 20),
    verify: (_) {
      verify(() => repository.watchNotes(query: '', categoryId: 'cat_work')).called(1);
    },
  );

  blocTest<NotesBloc, NotesState>(
    'pins a note through the repository',
    setUp: () {
      when(() => repository.setPinned(any(), isPinned: any(named: 'isPinned')))
          .thenAnswer((_) async {});
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const NotePinned(id: 'note-1', isPinned: true)),
    verify: (_) {
      verify(() => repository.setPinned('note-1', isPinned: true)).called(1);
    },
  );

  blocTest<NotesBloc, NotesState>(
    'deletes a note through the repository',
    setUp: () {
      when(() => repository.delete(any())).thenAnswer((_) async {});
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const NoteDeleted('note-1')),
    verify: (_) {
      verify(() => repository.delete('note-1')).called(1);
    },
  );
}
