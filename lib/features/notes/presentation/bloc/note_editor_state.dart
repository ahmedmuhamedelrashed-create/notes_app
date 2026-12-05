import 'package:equatable/equatable.dart';

import '../../domain/entities/note.dart';

enum NoteEditorStatus { loading, ready, failure }

class NoteEditorState extends Equatable {
  const NoteEditorState({
    this.status = NoteEditorStatus.loading,
    this.note,
    this.title = '',
    this.body = '',
    this.categoryId,
    this.isNew = false,
    this.isRevealed = true,
    this.hasPin = false,
    this.pinRejected = false,
    this.isDeleted = false,
    this.errorMessage,
  });

  final NoteEditorStatus status;
  final Note? note;
  final String title;
  final String body;
  final String? categoryId;

  /// True until the note has been written once.
  final bool isNew;

  /// False while a locked note is waiting for the PIN.
  final bool isRevealed;

  /// Whether a PIN exists, so the lock action knows whether to create one.
  final bool hasPin;

  /// Set when the last PIN attempt did not match.
  final bool pinRejected;

  final bool isDeleted;
  final String? errorMessage;

  bool get isLocked => note?.isLocked ?? false;

  bool get canEdit => status == NoteEditorStatus.ready && isRevealed;

  NoteEditorState copyWith({
    NoteEditorStatus? status,
    Note? note,
    String? title,
    String? body,
    String? categoryId,
    bool clearCategory = false,
    bool? isNew,
    bool? isRevealed,
    bool? hasPin,
    bool? pinRejected,
    bool? isDeleted,
    String? errorMessage,
  }) {
    return NoteEditorState(
      status: status ?? this.status,
      note: note ?? this.note,
      title: title ?? this.title,
      body: body ?? this.body,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      isNew: isNew ?? this.isNew,
      isRevealed: isRevealed ?? this.isRevealed,
      hasPin: hasPin ?? this.hasPin,
      pinRejected: pinRejected ?? this.pinRejected,
      isDeleted: isDeleted ?? this.isDeleted,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    note,
    title,
    body,
    categoryId,
    isNew,
    isRevealed,
    hasPin,
    pinRejected,
    isDeleted,
    errorMessage,
  ];
}
