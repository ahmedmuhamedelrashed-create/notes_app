import '../entities/category.dart';

abstract interface class CategoriesRepository {
  Stream<List<Category>> watchAll();

  /// Returns the new category id.
  Future<String> create(String name);

  /// Notes in the deleted category are kept and become uncategorized.
  Future<void> delete(String id);
}
