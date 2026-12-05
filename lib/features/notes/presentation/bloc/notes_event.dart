import 'package:equatable/equatable.dart';

import '../../domain/entities/note.dart';

sealed class NotesEvent extends Equatable {
  const NotesEvent();

  @override
  List<Object?> get props => [];
}

/// Starts (or restarts) the live query for the current query and filter.
final class NotesSubscriptionRequested extends NotesEvent {
  const NotesSubscriptionRequested();
}

final class NotesSearchChanged extends NotesEvent {
  const NotesSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class NotesCategoryFilterChanged extends NotesEvent {
  const NotesCategoryFilterChanged(this.categoryId);

  final String? categoryId;

  @override
  List<Object?> get props => [categoryId];
}

final class NotePinned extends NotesEvent {
  const NotePinned({required this.id, required this.isPinned});

  final String id;
  final bool isPinned;

  @override
  List<Object?> get props => [id, isPinned];
}

final class NoteDeleted extends NotesEvent {
  const NoteDeleted(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

/// Internal: a new page of results from the database stream.
final class NotesStreamUpdated extends NotesEvent {
  const NotesStreamUpdated(this.notes);

  final List<Note> notes;

  @override
  List<Object?> get props => [notes];
}

/// Internal: the database stream failed.
final class NotesStreamFailed extends NotesEvent {
  const NotesStreamFailed(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
