import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/note.dart';

/// Translation between the drift row and the domain entity. Keeping it in one
/// file means a schema change has exactly one place to be reflected.
extension NoteRowMapper on NoteRow {
  Note toEntity() {
    return Note(
      id: id,
      title: title,
      body: body,
      categoryId: categoryId,
      isPinned: isPinned,
      isLocked: isLocked,
      createdAt: createdAt,
      updatedAt: updatedAt,
      deletedAt: deletedAt,
      isDirty: isDirty,
      serverUpdatedAt: serverUpdatedAt,
    );
  }
}

extension NoteEntityMapper on Note {
  /// Every column is provided, so `insertOnConflictUpdate` updates the full
  /// content of an existing row and leaves sync bookkeeping it did not name
  /// (`syncError`) untouched.
  NotesTableCompanion toCompanion() {
    return NotesTableCompanion(
      id: Value(id),
      title: Value(title),
      body: Value(body),
      categoryId: Value(categoryId),
      isPinned: Value(isPinned),
      isLocked: Value(isLocked),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
      isDirty: Value(isDirty),
      serverUpdatedAt: Value(serverUpdatedAt),
    );
  }
}
