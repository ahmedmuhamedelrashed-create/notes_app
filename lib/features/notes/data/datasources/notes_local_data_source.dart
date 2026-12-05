import '../../../../core/database/daos/notes_dao.dart';
import '../../domain/entities/note.dart';
import '../models/note_mappers.dart';

/// Thin adapter over [NotesDao]: SQL stays in the DAO, entities stay in the
/// domain layer, and this class is the seam between them.
class NotesLocalDataSource {
  NotesLocalDataSource(this._dao);

  final NotesDao _dao;

  Stream<List<Note>> watchNotes({String query = '', String? categoryId}) {
    return _dao
        .watchVisibleNotes(query: query, categoryId: categoryId)
        .map((rows) => rows.map((row) => row.toEntity()).toList());
  }

  Future<Note?> findById(String id) async {
    final row = await _dao.findById(id);
    return row?.toEntity();
  }

  /// Creates or updates a note from local editing and marks it dirty.
  Future<void> saveLocal(Note note, DateTime updatedAt) {
    return _dao.saveLocal(note.toCompanion(), updatedAt);
  }

  Future<void> softDelete(String id, DateTime now) => _dao.softDelete(id, now);

  Future<void> setPinned(String id, bool isPinned, DateTime now) {
    return _dao.setPinned(id, isPinned, now);
  }

  Future<void> setLocked(String id, bool isLocked, DateTime now) {
    return _dao.setLocked(id, isLocked, now);
  }

  Future<List<Note>> dirtyNotes() async {
    final rows = await _dao.dirtyNotes();
    return rows.map((row) => row.toEntity()).toList();
  }

  /// Applies a row that came from the server: written as already synced.
  Future<void> applyRemote(Note note) {
    return _dao.upsert(note.copyWith(isDirty: false).toCompanion());
  }

  Future<void> markSynced(List<String> ids, DateTime serverTime) {
    return _dao.markSynced(ids, serverTime);
  }

  Future<void> markSyncFailed(List<String> ids, String message) {
    return _dao.markSyncFailed(ids, message);
  }

  Future<void> purgeDeleted(List<String> ids) => _dao.purgeDeleted(ids);

  Future<void> hardDelete(String id) => _dao.hardDelete(id);
}
