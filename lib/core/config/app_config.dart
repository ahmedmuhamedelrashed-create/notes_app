/// Build-time configuration.
///
/// Sync talks to a server that does not exist yet, so the base URL is supplied
/// at build time and defaults to empty. With an empty URL the app runs fully
/// offline and the sync layer reports itself as unconfigured instead of
/// failing at runtime:
///
/// ```
/// flutter run --dart-define=SYNC_BASE_URL=https://api.example.com/v1 \
///             --dart-define=SYNC_API_KEY=dev-token
/// ```
class AppConfig {
  const AppConfig({required this.syncBaseUrl, required this.syncApiKey});

  static const fromEnvironment = AppConfig(
    syncBaseUrl: String.fromEnvironment('SYNC_BASE_URL'),
    syncApiKey: String.fromEnvironment('SYNC_API_KEY'),
  );

  final String syncBaseUrl;
  final String syncApiKey;

  bool get syncEnabled => syncBaseUrl.isNotEmpty;
}
