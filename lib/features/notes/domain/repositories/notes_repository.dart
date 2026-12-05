import '../entities/note.dart';

/// The notes contract the presentation layer depends on. The implementation
/// lives in `data/` and is the only place that knows about drift or sync.
abstract interface class NotesRepository {
  /// Live list for the current search text and category filter.
  Stream<List<Note>> watchNotes({String query = '', String? categoryId});

  Future<Note?> findById(String id);

  /// Inserts or updates a note and flags it for the next sync.
  Future<void> save(Note note);

  /// Soft delete: the row stays as a tombstone until the server has it.
  Future<void> delete(String id);

  Future<void> setPinned(String id, {required bool isPinned});

  Future<void> setLocked(String id, {required bool isLocked});
}
