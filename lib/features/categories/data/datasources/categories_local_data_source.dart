import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/categories_dao.dart';
import '../../domain/entities/category.dart';

extension CategoryRowMapper on CategoryRow {
  Category toEntity() => Category(id: id, name: name, defaultKey: defaultKey);
}

class CategoriesLocalDataSource {
  CategoriesLocalDataSource(this._dao);

  final CategoriesDao _dao;

  Stream<List<Category>> watchAll() {
    return _dao.watchAll().map((rows) => rows.map((row) => row.toEntity()).toList());
  }

  Future<void> create(Category category) {
    return _dao.upsert(
      CategoriesTableCompanion.insert(
        id: category.id,
        name: Value(category.name),
        defaultKey: Value(category.defaultKey),
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<void> delete(String id) => _dao.deleteById(id);
}
