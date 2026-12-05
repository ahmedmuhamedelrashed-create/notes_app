import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/core/config/app_config.dart';
import 'package:notes_app/core/database/app_database.dart';
import 'package:notes_app/features/notes/data/datasources/notes_local_data_source.dart';
import 'package:notes_app/features/notes/data/repositories/notes_repository_impl.dart';
import 'package:notes_app/features/notes/domain/entities/note.dart';
import 'package:notes_app/features/notes/domain/repositories/notes_repository.dart';
import 'package:notes_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:notes_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:notes_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:notes_app/features/sync/data/datasources/sync_api.dart';
import 'package:notes_app/features/sync/data/models/note_payload.dart';
import 'package:notes_app/features/sync/data/models/sync_request.dart';
import 'package:notes_app/features/sync/data/models/sync_response.dart';
import 'package:notes_app/features/sync/data/repositories/sync_service.dart';
import 'package:notes_app/features/sync/domain/entities/sync_result.dart';
import 'package:notes_app/features/sync/domain/repositories/sync_repository.dart';

import '../../helpers/fakes.dart';
import '../../helpers/test_database.dart';

void main() {
  const enabledConfig = AppConfig(syncBaseUrl: 'https://sync.test/v1', syncApiKey: 'token');
  const disabledConfig = AppConfig(syncBaseUrl: '', syncApiKey: '');

  late AppDatabase database;
  late NotesRepository notes;
  late SettingsRepository settings;
  late FakeSyncApi api;
  late FakeConnectivity connectivity;
  late DateTime now;

  SyncRepository buildService({AppConfig config = enabledConfig}) {
    return SyncService(
      notes: NotesLocalDataSource(database.notesDao),
      settings: settings,
      api: api,
      connectivity: connectivity,
      config: config,
    );
  }

  Note note(String id, {String title = 'Title', DateTime? updatedAt}) {
    return Note(
      id: id,
      title: title,
      body: 'Body',
      createdAt: now,
      updatedAt: updatedAt ?? now,
    );
  }

  NotePayload remote(Note source, {DateTime? updatedAt, DateTime? deletedAt}) {
    return NotePayload(
      id: source.id,
      title: source.title,
      body: source.body,
      createdAt: source.createdAt,
      updatedAt: updatedAt ?? source.updatedAt,
      deletedAt: deletedAt,
    );
  }

  setUp(() {
    now = DateTime.utc(2026, 3, 1, 12);
    database = createTestDatabase();
    notes = NotesRepositoryImpl(local: NotesLocalDataSource(database.notesDao), clock: () => now);
    settings = SettingsRepositoryImpl(local: SettingsLocalDataSource(database.settingsDao));
    api = FakeSyncApi();
    connectivity = FakeConnectivity();
  });

  tearDown(() => database.close());

  group('SyncService', () {
    test('reports disabled when no server URL was configured', () async {
      final result = await buildService(config: disabledConfig).syncNow();

      expect(result.outcome, SyncOutcome.disabled);
      expect(api.callCount, 0);
    });

    test('reports offline without calling the server', () async {
      connectivity.online = false;

      final result = await buildService().syncNow();

      expect(result.outcome, SyncOutcome.offline);
      expect(api.callCount, 0);
    });

    test('pushes dirty notes, then marks them clean and stores the cursor', () async {
      await notes.save(note('note-1'));
      api.onSync = (_) => SyncResponse(
        cursor: 'cursor-1',
        serverTime: now.add(const Duration(seconds: 1)),
        changes: const [],
      );

      final result = await buildService().syncNow();

      expect(result.outcome, SyncOutcome.success);
      expect(result.pushed, 1);
      expect(api.lastRequest!.changes.single.id, 'note-1');
      expect(api.lastRequest!.cursor, isNull);

      final stored = await notes.findById('note-1');
      expect(stored!.isDirty, isFalse);
      expect((await settings.readSyncState()).cursor, 'cursor-1');
    });

    test('sends the stored cursor on the next run', () async {
      await settings.writeSyncState(cursor: 'cursor-1');
      api.onSync = (request) => SyncResponse(
        cursor: 'cursor-2',
        serverTime: now,
        changes: const [],
      );

      await buildService().syncNow();

      expect(api.lastRequest!.cursor, 'cursor-1');
      expect((await settings.readSyncState()).cursor, 'cursor-2');
    });

    test('pulls new notes from the server', () async {
      final incoming = note('note-remote', title: 'From server');
      api.onSync = (_) => SyncResponse(
        cursor: 'c1',
        serverTime: now,
        changes: [remote(incoming)],
      );

      final result = await buildService().syncNow();

      expect(result.pulled, 1);
      final stored = await notes.findById('note-remote');
      expect(stored!.title, 'From server');
      expect(stored.isDirty, isFalse);
    });

    test('a newer remote note overwrites the local copy', () async {
      await notes.save(note('note-1', title: 'Local'));
      final newer = now.add(const Duration(minutes: 5));
      api.onSync = (_) => SyncResponse(
        cursor: 'c1',
        serverTime: newer,
        changes: [remote(note('note-1', title: 'Remote'), updatedAt: newer)],
      );

      await buildService().syncNow();

      expect((await notes.findById('note-1'))!.title, 'Remote');
    });

    test('a newer local edit survives an older remote copy', () async {
      await notes.save(note('note-1', title: 'Local edit'));
      final older = now.subtract(const Duration(minutes: 5));
      api.onSync = (_) => SyncResponse(
        cursor: 'c1',
        serverTime: now,
        changes: [remote(note('note-1', title: 'Stale remote'), updatedAt: older)],
      );

      await buildService().syncNow();

      expect((await notes.findById('note-1'))!.title, 'Local edit');
    });

    test('a pushed deletion removes the tombstone locally', () async {
      await notes.save(note('note-1'));
      await notes.delete('note-1');
      api.onSync = (_) => SyncResponse(cursor: 'c1', serverTime: now, changes: const []);

      final result = await buildService().syncNow();

      expect(result.pushed, 1);
      expect(api.lastRequest!.changes.single.deletedAt, isNotNull);
      expect(await notes.findById('note-1'), isNull);
    });

    test('a remote deletion removes the local note', () async {
      await notes.save(note('note-1'));
      final deletedAt = now.add(const Duration(minutes: 1));
      api.onSync = (_) => SyncResponse(
        cursor: 'c1',
        serverTime: deletedAt,
        changes: [
          remote(note('note-1'), updatedAt: deletedAt, deletedAt: deletedAt),
        ],
      );

      await buildService().syncNow();

      expect(await notes.findById('note-1'), isNull);
    });

    test('a failed request keeps the notes dirty and records the error', () async {
      await notes.save(note('note-1'));
      api.failure = const SyncApiException('Sync server timed out.');

      final result = await buildService().syncNow();

      expect(result.outcome, SyncOutcome.failed);
      expect(result.message, 'Sync server timed out.');

      final stored = await notes.findById('note-1');
      expect(stored!.isDirty, isTrue);
      final row = await database.notesDao.findById('note-1');
      expect(row!.syncError, 'Sync server timed out.');
    });

    test('serialises timestamps as ISO-8601 UTC', () async {
      await notes.save(note('note-1'));
      api.onSync = (_) => SyncResponse(cursor: 'c1', serverTime: now, changes: const []);

      await buildService().syncNow();

      final json = api.lastRequest!.toJson();
      final change = (json['changes'] as List<dynamic>).single as Map<String, dynamic>;
      expect(change['updatedAt'], '2026-03-01T12:00:00.000Z');
    });
  });

  group('SyncRequest', () {
    test('encodes the cursor and changes', () {
      final request = SyncRequest(cursor: 'c1', changes: [remote(note('note-1'))]);

      expect(request.toJson(), {
        'cursor': 'c1',
        'changes': [
          {
            'id': 'note-1',
            'title': 'Title',
            'body': 'Body',
            'categoryId': null,
            'isPinned': false,
            'isLocked': false,
            'createdAt': '2026-03-01T12:00:00.000Z',
            'updatedAt': '2026-03-01T12:00:00.000Z',
            'deletedAt': null,
          },
        ],
      });
    });
  });
}
