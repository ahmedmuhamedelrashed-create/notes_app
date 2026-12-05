import '../../../../core/config/app_config.dart';
import '../../../../core/connectivity/connectivity_service.dart';
import '../../../notes/data/datasources/notes_local_data_source.dart';
import '../../../settings/domain/repositories/settings_repository.dart';
import '../../domain/entities/sync_result.dart';
import '../../domain/repositories/sync_repository.dart';
import '../datasources/sync_api.dart';
import '../models/note_payload.dart';
import '../models/sync_request.dart';

/// The whole sync algorithm, in one place.
///
/// Order matters:
///  1. push what is dirty, then mark it clean with the server's timestamp,
///  2. drop tombstones the server has accepted,
///  3. pull: apply each remote note only if it is newer than the local row,
///  4. store the cursor so the next call asks for changes since now.
///
/// Conflicts are last-write-wins on `updatedAt`. A local row that is dirty and
/// newer than the remote copy is left alone: it will be pushed next round.
class SyncService implements SyncRepository {
  SyncService({
    required NotesLocalDataSource notes,
    required SettingsRepository settings,
    required SyncApi api,
    required ConnectivityService connectivity,
    required AppConfig config,
  }) : _notes = notes,
       _settings = settings,
       _api = api,
       _connectivity = connectivity,
       _config = config;

  final NotesLocalDataSource _notes;
  final SettingsRepository _settings;
  final SyncApi _api;
  final ConnectivityService _connectivity;
  final AppConfig _config;

  @override
  bool get isConfigured => _config.syncEnabled;

  @override
  Future<SyncResult> syncNow() async {
    if (!isConfigured) {
      return const SyncResult(outcome: SyncOutcome.disabled);
    }
    if (!await _connectivity.isOnline()) {
      return const SyncResult(outcome: SyncOutcome.offline);
    }

    final dirty = await _notes.dirtyNotes();
    final syncState = await _settings.readSyncState();

    try {
      final response = await _api.sync(
        SyncRequest(
          cursor: syncState.cursor,
          changes: dirty.map(NotePayload.fromNote).toList(),
        ),
      );

      final pushedIds = dirty.map((note) => note.id).toList();
      await _notes.markSynced(pushedIds, response.serverTime);
      await _notes.purgeDeleted(
        dirty.where((note) => note.isDeleted).map((note) => note.id).toList(),
      );

      var pulled = 0;
      for (final remote in response.changes) {
        if (await _applyRemote(remote)) pulled++;
      }

      await _settings.writeSyncState(
        cursor: response.cursor,
        lastSyncedAt: response.serverTime,
      );

      return SyncResult(
        outcome: SyncOutcome.success,
        pushed: pushedIds.length,
        pulled: pulled,
        completedAt: response.serverTime,
      );
    } on SyncApiException catch (error) {
      await _notes.markSyncFailed(dirty.map((note) => note.id).toList(), error.message);
      return SyncResult(outcome: SyncOutcome.failed, message: error.message);
    }
  }

  Future<bool> _applyRemote(NotePayload remote) async {
    final local = await _notes.findById(remote.id);

    if (local == null) {
      if (remote.deletedAt != null) return false;
      await _notes.applyRemote(remote.toNote());
      return true;
    }

    // Local edit is newer (or exactly as new): keep it, it will be pushed.
    if (!remote.updatedAt.isAfter(local.updatedAt)) return false;

    if (remote.deletedAt != null) {
      await _notes.hardDelete(remote.id);
      return true;
    }

    await _notes.applyRemote(remote.toNote());
    return true;
  }
}
