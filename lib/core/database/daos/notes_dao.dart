import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/notes_table.dart';

part 'notes_dao.g.dart';

/// Every read and write of the notes table goes through here, so the SQL lives
/// in one place instead of being spread across repositories and blocs.
@DriftAccessor(tables: [NotesTable])
class NotesDao extends DatabaseAccessor<AppDatabase> with _$NotesDaoMixin {
  NotesDao(super.db);

  /// Notes visible in the UI: pinned first, then most recently edited.
  ///
  /// Search is a plain LIKE over title and body. SQLite's LIKE folds case for
  /// ASCII, and Arabic has no case to fold, so no extra collation is needed.
  Stream<List<NoteRow>> watchVisibleNotes({String query = '', String? categoryId}) {
    final statement = select(notesTable)..where((row) => row.deletedAt.isNull());

    final trimmed = query.trim();
    if (trimmed.isNotEmpty) {
      final pattern = '%$trimmed%';
      statement.where((row) => row.title.like(pattern) | row.body.like(pattern));
    }
    if (categoryId != null) {
      statement.where((row) => row.categoryId.equals(categoryId));
    }

    statement.orderBy([
      (row) => OrderingTerm.desc(row.isPinned),
      (row) => OrderingTerm.desc(row.updatedAt),
    ]);
    return statement.watch();
  }

  Stream<NoteRow?> watchById(String id) {
    return (select(notesTable)..where((row) => row.id.equals(id))).watchSingleOrNull();
  }

  Future<NoteRow?> findById(String id) {
    return (select(notesTable)..where((row) => row.id.equals(id))).getSingleOrNull();
  }

  Future<List<NoteRow>> dirtyNotes() {
    return (select(notesTable)..where((row) => row.isDirty.equals(true))).get();
  }

  Future<void> upsert(NotesTableCompanion row) {
    return into(notesTable).insertOnConflictUpdate(row);
  }

  /// Creates or updates a note from local editing. The timestamp and the
  /// dirty flag are set here, so no caller can forget them.
  Future<void> saveLocal(NotesTableCompanion note, DateTime updatedAt) {
    return into(notesTable).insertOnConflictUpdate(
      note.copyWith(updatedAt: Value(updatedAt), isDirty: const Value(true)),
    );
  }

  Future<void> setPinned(String id, bool isPinned, DateTime now) {
    return (update(notesTable)..where((row) => row.id.equals(id))).write(
      NotesTableCompanion(
        isPinned: Value(isPinned),
        updatedAt: Value(now),
        isDirty: const Value(true),
      ),
    );
  }

  Future<void> setLocked(String id, bool isLocked, DateTime now) {
    return (update(notesTable)..where((row) => row.id.equals(id))).write(
      NotesTableCompanion(
        isLocked: Value(isLocked),
        updatedAt: Value(now),
        isDirty: const Value(true),
      ),
    );
  }

  Future<void> softDelete(String id, DateTime now) {
    return (update(notesTable)..where((row) => row.id.equals(id))).write(
      NotesTableCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
        isDirty: const Value(true),
        isPinned: const Value(false),
      ),
    );
  }

  /// Called after the server accepted a push: the rows are no longer pending.
  Future<void> markSynced(List<String> ids, DateTime serverTime) {
    if (ids.isEmpty) return Future<void>.value();
    return (update(notesTable)..where((row) => row.id.isIn(ids))).write(
      NotesTableCompanion(
        isDirty: const Value(false),
        serverUpdatedAt: Value(serverTime),
        syncError: const Value(null),
      ),
    );
  }

  Future<void> markSyncFailed(List<String> ids, String message) {
    if (ids.isEmpty) return Future<void>.value();
    return (update(notesTable)..where((row) => row.id.isIn(ids))).write(
      NotesTableCompanion(syncError: Value(message)),
    );
  }

  /// A tombstone has served its purpose once the server has it.
  Future<void> purgeDeleted(List<String> ids) {
    if (ids.isEmpty) return Future<void>.value();
    return (delete(notesTable)
          ..where((row) => row.id.isIn(ids) & row.deletedAt.isNotNull()))
        .go();
  }

  Future<void> hardDelete(String id) {
    return (delete(notesTable)..where((row) => row.id.equals(id))).go();
  }
}
