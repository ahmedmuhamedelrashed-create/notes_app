import '../models/sync_request.dart';
import '../models/sync_response.dart';

/// The server contract. `DioSyncApi` is the real implementation; tests use a
/// fake, which is why nothing outside `data/` sees HTTP types.
abstract interface class SyncApi {
  Future<SyncResponse> sync(SyncRequest request);
}

class SyncApiException implements Exception {
  const SyncApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
