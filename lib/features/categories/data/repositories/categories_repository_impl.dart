import 'package:uuid/uuid.dart';

import '../../domain/entities/category.dart';
import '../../domain/repositories/categories_repository.dart';
import '../datasources/categories_local_data_source.dart';

class CategoriesRepositoryImpl implements CategoriesRepository {
  CategoriesRepositoryImpl({required CategoriesLocalDataSource local, Uuid? uuid})
    : _local = local,
      _uuid = uuid ?? const Uuid();

  final CategoriesLocalDataSource _local;
  final Uuid _uuid;

  @override
  Stream<List<Category>> watchAll() => _local.watchAll();

  @override
  Future<String> create(String name) async {
    final id = _uuid.v4();
    await _local.create(Category(id: id, name: name.trim()));
    return id;
  }

  @override
  Future<void> delete(String id) => _local.delete(id);
}
