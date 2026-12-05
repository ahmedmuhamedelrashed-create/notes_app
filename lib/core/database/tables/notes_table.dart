import 'package:drift/drift.dart';

import 'categories_table.dart';

/// The single source of truth for note content.
///
/// Sync bookkeeping lives on the same row on purpose: the local row is the
/// record the sync layer reconciles, so there is no second "pending changes"
/// table that can drift out of step with the note itself.
@DataClassName('NoteRow')
class NotesTable extends Table {
  @override
  String get tableName => 'notes';

  TextColumn get id => text()();
  TextColumn get title => text().withDefault(const Constant(''))();
  TextColumn get body => text().withDefault(const Constant(''))();
  TextColumn get categoryId =>
      text().nullable().references(CategoriesTable, #id, onDelete: KeyAction.setNull)();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  BoolColumn get isLocked => boolean().withDefault(const Constant(false))();

  /// Set on delete instead of removing the row: the tombstone has to reach the
  /// server before the row can go away for good.
  DateTimeColumn get deletedAt => dateTime().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  /// True while this row holds local changes the server has not acknowledged.
  BoolColumn get isDirty => boolean().withDefault(const Constant(true))();

  /// Last server-side version stamp for this note, used for conflict checks.
  DateTimeColumn get serverUpdatedAt => dateTime().nullable()();

  /// Last push error, cleared on the next successful push.
  TextColumn get syncError => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
