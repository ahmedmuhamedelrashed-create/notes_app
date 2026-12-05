import 'package:equatable/equatable.dart';

/// A note as the rest of the app sees it: no drift rows, no JSON, no widget
/// types. Everything outside `data/` works with this class.
class Note extends Equatable {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    this.categoryId,
    this.isPinned = false,
    this.isLocked = false,
    this.deletedAt,
    this.isDirty = true,
    this.serverUpdatedAt,
  });

  final String id;
  final String title;
  final String body;
  final String? categoryId;
  final bool isPinned;

  /// The note requires the app PIN before its content is shown. The flag is
  /// synced; whether it is *currently* revealed is session state in the bloc.
  final bool isLocked;

  final DateTime createdAt;
  final DateTime updatedAt;

  /// Soft-delete tombstone. Non-null means the note is on its way out and
  /// only kept so the deletion can reach the server.
  final DateTime? deletedAt;

  /// Local changes the server has not acknowledged yet.
  final bool isDirty;
  final DateTime? serverUpdatedAt;

  bool get isDeleted => deletedAt != null;

  bool get isEmpty => title.trim().isEmpty && body.trim().isEmpty;

  Note copyWith({
    String? title,
    String? body,
    String? categoryId,
    bool removeCategory = false,
    bool? isPinned,
    bool? isLocked,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool? isDirty,
    DateTime? serverUpdatedAt,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      categoryId: removeCategory ? null : (categoryId ?? this.categoryId),
      isPinned: isPinned ?? this.isPinned,
      isLocked: isLocked ?? this.isLocked,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      isDirty: isDirty ?? this.isDirty,
      serverUpdatedAt: serverUpdatedAt ?? this.serverUpdatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    body,
    categoryId,
    isPinned,
    isLocked,
    createdAt,
    updatedAt,
    deletedAt,
    isDirty,
    serverUpdatedAt,
  ];
}
