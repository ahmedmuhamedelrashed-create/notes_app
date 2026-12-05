import '../../domain/entities/note.dart';
import '../../domain/repositories/notes_repository.dart';
import '../datasources/notes_local_data_source.dart';

class NotesRepositoryImpl implements NotesRepository {
  NotesRepositoryImpl({required NotesLocalDataSource local, DateTime Function()? clock})
    : _local = local,
      _clock = clock ?? _utcNow;

  final NotesLocalDataSource _local;
  final DateTime Function() _clock;

  static DateTime _utcNow() => DateTime.now().toUtc();

  @override
  Stream<List<Note>> watchNotes({String query = '', String? categoryId}) {
    return _local.watchNotes(query: query, categoryId: categoryId);
  }

  @override
  Future<Note?> findById(String id) => _local.findById(id);

  @override
  Future<void> save(Note note) => _local.saveLocal(note, _clock());

  @override
  Future<void> delete(String id) => _local.softDelete(id, _clock());

  @override
  Future<void> setPinned(String id, {required bool isPinned}) {
    return _local.setPinned(id, isPinned, _clock());
  }

  @override
  Future<void> setLocked(String id, {required bool isLocked}) {
    return _local.setLocked(id, isLocked, _clock());
  }
}
