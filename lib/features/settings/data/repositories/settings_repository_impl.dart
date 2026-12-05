import '../../../../core/lock/pin_hasher.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_data_source.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl({required SettingsLocalDataSource local, PinHasher? hasher})
    : _local = local,
      _hasher = hasher ?? const PinHasher();

  final SettingsLocalDataSource _local;
  final PinHasher _hasher;

  @override
  Stream<AppSettings> watch() => _local.watch();

  @override
  Future<AppSettings> read() => _local.read();

  @override
  Future<void> setThemeMode(AppThemeMode mode) => _local.setThemeMode(mode);

  @override
  Future<void> setLanguage(String languageCode) => _local.setLanguage(languageCode);

  @override
  Future<void> setPin(String pin) async {
    final salt = _hasher.generateSalt();
    await _local.setPin(hash: _hasher.hash(pin, salt), salt: salt);
  }

  @override
  Future<bool> verifyPin(String pin) async {
    final stored = await _local.readPin();
    if (stored.hash == null || stored.salt == null) return false;
    return _hasher.verify(pin: pin, salt: stored.salt!, expectedHash: stored.hash!);
  }

  @override
  Future<void> clearPin() => _local.clearPin();

  @override
  Future<({String? cursor, DateTime? lastSyncedAt})> readSyncState() => _local.readSyncState();

  @override
  Future<void> writeSyncState({required String? cursor, DateTime? lastSyncedAt}) {
    return _local.writeSyncState(cursor: cursor, lastSyncedAt: lastSyncedAt);
  }
}
