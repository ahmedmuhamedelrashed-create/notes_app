import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/core/database/app_database.dart';
import 'package:notes_app/features/notes/data/datasources/notes_local_data_source.dart';
import 'package:notes_app/features/notes/data/repositories/notes_repository_impl.dart';
import 'package:notes_app/features/notes/domain/entities/note.dart';
import 'package:notes_app/features/notes/domain/repositories/notes_repository.dart';

import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase database;
  late NotesRepository repository;
  var clock = DateTime.utc(2026, 1, 1, 9);

  Note buildNote(String id, {String title = 'Title', String body = 'Body', String? categoryId}) {
    return Note(
      id: id,
      title: title,
      body: body,
      categoryId: categoryId,
      createdAt: clock,
      updatedAt: clock,
    );
  }

  setUp(() async {
    clock = DateTime.utc(2026, 1, 1, 9);
    database = createTestDatabase();
    repository = NotesRepositoryImpl(
      local: NotesLocalDataSource(database.notesDao),
      clock: () => clock,
    );
  });

  tearDown(() => database.close());

  group('NotesRepository', () {
    test('saves a note and streams it back', () async {
      await repository.save(buildNote('note-1'));

      final notes = await repository.watchNotes().first;

      expect(notes, hasLength(1));
      expect(notes.single.title, 'Title');
      expect(notes.single.isDirty, isTrue);
    });

    test('updates an existing note instead of duplicating it', () async {
      await repository.save(buildNote('note-1'));
      clock = clock.add(const Duration(minutes: 5));
      await repository.save(buildNote('note-1', title: 'Edited'));

      final notes = await repository.watchNotes().first;

      expect(notes, hasLength(1));
      expect(notes.single.title, 'Edited');
      expect(notes.single.updatedAt, clock);
    });

    test('search matches title and body', () async {
      await repository.save(buildNote('note-1', title: 'Groceries', body: 'milk and bread'));
      await repository.save(buildNote('note-2', title: 'Ideas', body: 'a grocery list app'));

      final byTitle = await repository.watchNotes(query: 'Groceries').first;
      final byBody = await repository.watchNotes(query: 'grocery').first;

      expect(byTitle.map((note) => note.id), ['note-1']);
      expect(byBody.map((note) => note.id), ['note-2']);
    });

    test('search is case-insensitive for latin text', () async {
      await repository.save(buildNote('note-1', title: 'Meeting notes'));

      final results = await repository.watchNotes(query: 'meeting').first;

      expect(results, hasLength(1));
    });

    test('filters by category', () async {
      await repository.save(buildNote('note-1', categoryId: 'cat_work'));
      await repository.save(buildNote('note-2'));

      final work = await repository.watchNotes(categoryId: 'cat_work').first;

      expect(work.map((note) => note.id), ['note-1']);
    });

    test('pinned notes come first', () async {
      await repository.save(buildNote('note-old'));
      clock = clock.add(const Duration(minutes: 1));
      await repository.save(buildNote('note-new'));
      await repository.setPinned('note-old', isPinned: true);

      final notes = await repository.watchNotes().first;

      expect(notes.first.id, 'note-old');
      expect(notes.first.isPinned, isTrue);
    });

    test('delete keeps a tombstone instead of removing the row', () async {
      await repository.save(buildNote('note-1'));
      clock = clock.add(const Duration(minutes: 1));

      await repository.delete('note-1');

      expect(await repository.watchNotes().first, isEmpty);
      final stored = await repository.findById('note-1');
      expect(stored, isNotNull);
      expect(stored!.isDeleted, isTrue);
      expect(stored.isDirty, isTrue);
    });

    test('locking a note is persisted', () async {
      await repository.save(buildNote('note-1'));

      await repository.setLocked('note-1', isLocked: true);

      final stored = await repository.findById('note-1');
      expect(stored!.isLocked, isTrue);
      expect(stored.isDirty, isTrue);
    });
  });
}
