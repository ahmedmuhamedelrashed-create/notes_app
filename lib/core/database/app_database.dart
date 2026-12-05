import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'daos/categories_dao.dart';
import 'daos/notes_dao.dart';
import 'daos/settings_dao.dart';
import 'seed/default_categories.dart';
import 'tables/app_settings_table.dart';
import 'tables/categories_table.dart';
import 'tables/notes_table.dart';

part 'app_database.g.dart';

/// The local database is the app's source of truth. Every screen reads from
/// it; the sync layer only ever reconciles rows into it.
///
/// DateTime columns are stored as ISO-8601 text (see `build.yaml`), which keeps
/// the sub-second precision the last-write-wins merge depends on.
@DriftDatabase(
  tables: [NotesTable, CategoriesTable, AppSettingsTable],
  daos: [NotesDao, CategoriesDao, SettingsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the on-device database (a file on mobile, WASM SQLite on the web). Tests pass a `NativeDatabase.memory()`
  /// instead, which is why the executor is a constructor argument.
  AppDatabase.open()
    : super(
        driftDatabase(
          name: 'notes_app',
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
          ),
        ),
      );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      final now = DateTime.now().toUtc();
      for (final seed in defaultCategorySeeds) {
        await into(categoriesTable).insert(
          CategoriesTableCompanion.insert(
            id: seed.id,
            createdAt: now,
            defaultKey: Value(seed.defaultKey),
          ),
        );
      }
      await into(appSettingsTable).insert(
        AppSettingsTableCompanion.insert(id: const Value(1)),
      );
    },
    onUpgrade: (m, from, to) async {
      // Version 1 is the first release. On the next schema change bump
      // schemaVersion and add one guarded step per version, e.g.
      // if (from < 2) await m.addColumn(notesTable, notesTable.archivedAt);
    },
    beforeOpen: (details) async {
      // Off by default in SQLite; the notes.category_id reference needs it.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
