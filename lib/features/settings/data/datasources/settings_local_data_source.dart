import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/settings_dao.dart';
import '../../domain/entities/app_settings.dart';

extension AppSettingsRowMapper on AppSettingsRow {
  AppSettings toEntity() {
    return AppSettings(
      themeMode: AppThemeMode.values.firstWhere(
        (mode) => mode.name == themeMode,
        orElse: () => AppThemeMode.system,
      ),
      languageCode: localeCode,
      hasPin: pinHash != null,
      lastSyncedAt: lastSyncedAt,
    );
  }
}

class SettingsLocalDataSource {
  SettingsLocalDataSource(this._dao);

  final SettingsDao _dao;

  Stream<AppSettings> watch() => _dao.watch().map((row) => row.toEntity());

  Future<AppSettings> read() async => (await _dao.read()).toEntity();

  Future<void> setThemeMode(AppThemeMode mode) {
    return _dao.patch(AppSettingsTableCompanion(themeMode: Value(mode.name)));
  }

  Future<void> setLanguage(String languageCode) {
    return _dao.patch(AppSettingsTableCompanion(localeCode: Value(languageCode)));
  }

  Future<({String? hash, String? salt})> readPin() async {
    final row = await _dao.read();
    return (hash: row.pinHash, salt: row.pinSalt);
  }

  Future<void> setPin({required String hash, required String salt}) {
    return _dao.patch(AppSettingsTableCompanion(pinHash: Value(hash), pinSalt: Value(salt)));
  }

  Future<void> clearPin() {
    return _dao.patch(const AppSettingsTableCompanion(pinHash: Value(null), pinSalt: Value(null)));
  }

  Future<({String? cursor, DateTime? lastSyncedAt})> readSyncState() async {
    final row = await _dao.read();
    return (cursor: row.syncCursor, lastSyncedAt: row.lastSyncedAt);
  }

  Future<void> writeSyncState({required String? cursor, DateTime? lastSyncedAt}) {
    return _dao.patch(
      AppSettingsTableCompanion(
        syncCursor: Value(cursor),
        lastSyncedAt: Value(lastSyncedAt),
      ),
    );
  }
}
