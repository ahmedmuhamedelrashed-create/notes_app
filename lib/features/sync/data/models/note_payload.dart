import '../../../notes/domain/entities/note.dart';

/// Wire shape of a note. The server contract in `docs/sync.md` mirrors these
/// field names exactly; the local schema is free to differ.
class NotePayload {
  const NotePayload({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    this.categoryId,
    this.isPinned = false,
    this.isLocked = false,
    this.deletedAt,
  });

  factory NotePayload.fromNote(Note note) {
    return NotePayload(
      id: note.id,
      title: note.title,
      body: note.body,
      categoryId: note.categoryId,
      isPinned: note.isPinned,
      isLocked: note.isLocked,
      createdAt: note.createdAt,
      updatedAt: note.updatedAt,
      deletedAt: note.deletedAt,
    );
  }

  factory NotePayload.fromJson(Map<String, dynamic> json) {
    return NotePayload(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      categoryId: json['categoryId'] as String?,
      isPinned: json['isPinned'] as bool? ?? false,
      isLocked: json['isLocked'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String).toUtc(),
      updatedAt: DateTime.parse(json['updatedAt'] as String).toUtc(),
      deletedAt: json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String).toUtc(),
    );
  }

  final String id;
  final String title;
  final String body;
  final String? categoryId;
  final bool isPinned;
  final bool isLocked;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Note toNote() {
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
      isDirty: false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'categoryId': categoryId,
      'isPinned': isPinned,
      'isLocked': isLocked,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'updatedAt': updatedAt.toUtc().toIso8601String(),
      'deletedAt': deletedAt?.toUtc().toIso8601String(),
    };
  }
}
