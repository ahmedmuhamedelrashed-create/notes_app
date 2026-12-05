import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/app_settings_table.dart';

part 'settings_dao.g.dart';

/// The settings table holds exactly one row, created on install.
@DriftAccessor(tables: [AppSettingsTable])
class SettingsDao extends DatabaseAccessor<AppDatabase> with _$SettingsDaoMixin {
  SettingsDao(super.db);

  static const rowId = 1;

  Stream<AppSettingsRow> watch() {
    return (select(appSettingsTable)..where((row) => row.id.equals(rowId))).watchSingle();
  }

  Future<AppSettingsRow> read() {
    return (select(appSettingsTable)..where((row) => row.id.equals(rowId))).getSingle();
  }

  Future<void> patch(AppSettingsTableCompanion changes) {
    return (update(appSettingsTable)..where((row) => row.id.equals(rowId))).write(changes);
  }
}
