import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/categories_table.dart';

part 'categories_dao.g.dart';

@DriftAccessor(tables: [CategoriesTable])
class CategoriesDao extends DatabaseAccessor<AppDatabase> with _$CategoriesDaoMixin {
  CategoriesDao(super.db);

  Stream<List<CategoryRow>> watchAll() {
    return (select(categoriesTable)
          ..orderBy([(row) => OrderingTerm.asc(row.createdAt)]))
        .watch();
  }

  Future<List<CategoryRow>> findAll() => select(categoriesTable).get();

  Future<void> upsert(CategoriesTableCompanion row) {
    return into(categoriesTable).insertOnConflictUpdate(row);
  }

  /// Deleting a category keeps its notes: the foreign key is declared with
  /// `ON DELETE SET NULL` and `PRAGMA foreign_keys` is enabled on open.
  Future<void> deleteById(String id) {
    return (delete(categoriesTable)..where((row) => row.id.equals(id))).go();
  }
}
