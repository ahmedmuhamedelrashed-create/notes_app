import 'package:notes_app/core/connectivity/connectivity_service.dart';
import 'package:notes_app/features/categories/domain/entities/category.dart';
import 'package:notes_app/features/categories/domain/repositories/categories_repository.dart';
import 'package:notes_app/features/notes/domain/entities/note.dart';
import 'package:notes_app/features/notes/domain/repositories/notes_repository.dart';
import 'package:notes_app/features/sync/data/datasources/sync_api.dart';
import 'package:notes_app/features/sync/data/models/sync_request.dart';
import 'package:notes_app/features/sync/data/models/sync_response.dart';
import 'package:notes_app/features/sync/domain/entities/sync_result.dart';
import 'package:notes_app/features/sync/domain/repositories/sync_repository.dart';

/// Connectivity that the test drives by hand.
class FakeConnectivity implements ConnectivityService {
  FakeConnectivity({this.online = true});

  bool online;

  @override
  Future<bool> isOnline() async => online;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

/// Server stand-in: records the request and answers with whatever the test
/// configured, or throws what the test configured.
class FakeSyncApi implements SyncApi {
  SyncRequest? lastRequest;
  int callCount = 0;
  SyncApiException? failure;
  SyncResponse Function(SyncRequest request)? onSync;

  @override
  Future<SyncResponse> sync(SyncRequest request) async {
    callCount++;
    lastRequest = request;
    final error = failure;
    if (error != null) throw error;
    return onSync!(request);
  }
}

class FakeSyncRepository implements SyncRepository {
  FakeSyncRepository({this.isConfigured = true, this.result});

  @override
  final bool isConfigured;

  final SyncResult? result;

  @override
  Future<SyncResult> syncNow() async => result ?? const SyncResult(outcome: SyncOutcome.success);
}

/// Notes repository backed by a list, for widget tests: no SQLite, no timers,
/// and the filtering rules the list page depends on.
class FakeNotesRepository implements NotesRepository {
  FakeNotesRepository([List<Note> seed = const []]) : notes = [...seed];

  final List<Note> notes;

  @override
  Stream<List<Note>> watchNotes({String query = '', String? categoryId}) {
    final needle = query.trim().toLowerCase();
    final filtered = notes.where((note) {
      final matchesQuery =
          needle.isEmpty ||
          note.title.toLowerCase().contains(needle) ||
          note.body.toLowerCase().contains(needle);
      final matchesCategory = categoryId == null || note.categoryId == categoryId;
      return matchesQuery && matchesCategory;
    }).toList();
    return Stream<List<Note>>.value(filtered);
  }

  @override
  Future<Note?> findById(String id) async {
    for (final note in notes) {
      if (note.id == id) return note;
    }
    return null;
  }

  @override
  Future<void> save(Note note) async {
    notes.removeWhere((existing) => existing.id == note.id);
    notes.add(note);
  }

  @override
  Future<void> delete(String id) async => notes.removeWhere((note) => note.id == id);

  @override
  Future<void> setPinned(String id, {required bool isPinned}) async {
    final index = notes.indexWhere((note) => note.id == id);
    if (index == -1) return;
    notes[index] = notes[index].copyWith(isPinned: isPinned);
  }

  @override
  Future<void> setLocked(String id, {required bool isLocked}) async {
    final index = notes.indexWhere((note) => note.id == id);
    if (index == -1) return;
    notes[index] = notes[index].copyWith(isLocked: isLocked);
  }
}

class FakeCategoriesRepository implements CategoriesRepository {
  FakeCategoriesRepository([List<Category>? seed])
    : categories = seed ?? const [
        Category(id: 'cat_personal', name: '', defaultKey: 'categoryPersonal'),
        Category(id: 'cat_work', name: '', defaultKey: 'categoryWork'),
      ];

  final List<Category> categories;

  @override
  Stream<List<Category>> watchAll() => Stream<List<Category>>.value(categories);

  @override
  Future<String> create(String name) async {
    final category = Category(id: 'cat-${categories.length}', name: name);
    categories.add(category);
    return category.id;
  }

  @override
  Future<void> delete(String id) async => categories.removeWhere((category) => category.id == id);
}
