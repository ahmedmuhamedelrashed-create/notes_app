import '../entities/sync_result.dart';

abstract interface class SyncRepository {
  /// False when no server URL was configured at build time.
  bool get isConfigured;

  /// Runs one push+pull round trip. Safe to call often: it no-ops when
  /// offline, unconfigured, or when there is nothing to send.
  Future<SyncResult> syncNow();
}
