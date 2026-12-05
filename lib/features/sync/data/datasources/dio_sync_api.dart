import 'package:dio/dio.dart';

import '../../../../core/config/app_config.dart';
import '../models/sync_request.dart';
import '../models/sync_response.dart';
import 'sync_api.dart';

/// `POST {baseUrl}/sync`.
///
/// Nothing here has been run against a real server: there is no backend for
/// this project. The request and response shapes match `docs/sync.md`, which
/// also lists what a minimal server has to implement.
class DioSyncApi implements SyncApi {
  DioSyncApi({required Dio dio}) : _dio = dio;

  factory DioSyncApi.fromConfig(AppConfig config) {
    return DioSyncApi(
      dio: Dio(
        BaseOptions(
          baseUrl: config.syncBaseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 20),
          contentType: Headers.jsonContentType,
          headers: {
            if (config.syncApiKey.isNotEmpty) 'Authorization': 'Bearer ${config.syncApiKey}',
          },
        ),
      ),
    );
  }

  final Dio _dio;

  @override
  Future<SyncResponse> sync(SyncRequest request) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/sync',
        data: request.toJson(),
      );
      final body = response.data;
      if (body == null) {
        throw const SyncApiException('The sync server returned an empty body.');
      }
      return SyncResponse.fromJson(body);
    } on DioException catch (error) {
      throw SyncApiException(_describe(error));
    } on FormatException {
      throw const SyncApiException('The sync server returned malformed JSON.');
    }
  }

  String _describe(DioException error) {
    final status = error.response?.statusCode;
    if (status == 401 || status == 403) {
      return 'Sync server rejected the API key.';
    }
    if (status != null) {
      return 'Sync server responded with HTTP $status.';
    }
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => 'Sync server timed out.',
      DioExceptionType.connectionError => 'Could not reach the sync server.',
      _ => 'Sync failed: ${error.message ?? error.type.name}.',
    };
  }
}

/// Used when `SYNC_BASE_URL` was not provided at build time. It never runs a
/// request; the service checks `AppConfig.syncEnabled` first and reports the
/// unconfigured state to the UI.
class UnconfiguredSyncApi implements SyncApi {
  const UnconfiguredSyncApi();

  @override
  Future<SyncResponse> sync(SyncRequest request) {
    throw const SyncApiException('Sync is not configured. See docs/sync.md.');
  }
}
