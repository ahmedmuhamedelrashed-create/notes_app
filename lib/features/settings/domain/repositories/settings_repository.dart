import '../entities/app_settings.dart';

abstract interface class SettingsRepository {
  Stream<AppSettings> watch();

  Future<AppSettings> read();

  Future<void> setThemeMode(AppThemeMode mode);

  Future<void> setLanguage(String languageCode);

  /// Stores a salted hash of [pin]; the PIN itself is never persisted.
  Future<void> setPin(String pin);

  Future<bool> verifyPin(String pin);

  Future<void> clearPin();

  /// Opaque token returned by the sync endpoint, plus when it was applied.
  Future<({String? cursor, DateTime? lastSyncedAt})> readSyncState();

  Future<void> writeSyncState({required String? cursor, DateTime? lastSyncedAt});
}
