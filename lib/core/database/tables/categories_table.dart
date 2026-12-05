import 'package:drift/drift.dart';

/// A user-visible grouping for notes.
///
/// Built-in categories keep a [defaultKey] so their label can follow the
/// active language; categories created by the user only carry a [name].
@DataClassName('CategoryRow')
class CategoriesTable extends Table {
  @override
  String get tableName => 'categories';

  TextColumn get id => text()();
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get defaultKey => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
