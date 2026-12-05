import 'package:equatable/equatable.dart';

sealed class NoteEditorEvent extends Equatable {
  const NoteEditorEvent();

  @override
  List<Object?> get props => [];
}

/// [noteId] null opens a blank note that only reaches the database once it has
/// content.
final class NoteEditorStarted extends NoteEditorEvent {
  const NoteEditorStarted(this.noteId);

  final String? noteId;

  @override
  List<Object?> get props => [noteId];
}

final class NoteEditorTitleChanged extends NoteEditorEvent {
  const NoteEditorTitleChanged(this.title);

  final String title;

  @override
  List<Object?> get props => [title];
}

final class NoteEditorBodyChanged extends NoteEditorEvent {
  const NoteEditorBodyChanged(this.body);

  final String body;

  @override
  List<Object?> get props => [body];
}

final class NoteEditorCategoryChanged extends NoteEditorEvent {
  const NoteEditorCategoryChanged(this.categoryId);

  final String? categoryId;

  @override
  List<Object?> get props => [categoryId];
}

final class NoteEditorUnlockRequested extends NoteEditorEvent {
  const NoteEditorUnlockRequested(this.pin);

  final String pin;

  @override
  List<Object?> get props => [pin];
}

final class NoteEditorLockEnabled extends NoteEditorEvent {
  const NoteEditorLockEnabled();
}

final class NoteEditorLockDisabled extends NoteEditorEvent {
  const NoteEditorLockDisabled(this.pin);

  final String pin;

  @override
  List<Object?> get props => [pin];
}

final class NoteEditorDeleted extends NoteEditorEvent {
  const NoteEditorDeleted();
}

final class NoteEditorSaveRequested extends NoteEditorEvent {
  const NoteEditorSaveRequested();
}

final class NoteEditorPinErrorCleared extends NoteEditorEvent {
  const NoteEditorPinErrorCleared();
}
