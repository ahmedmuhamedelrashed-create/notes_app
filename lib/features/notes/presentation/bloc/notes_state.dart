import 'package:equatable/equatable.dart';

import '../../domain/entities/note.dart';

enum NotesStatus { loading, ready, failure }

class NotesState extends Equatable {
  const NotesState({
    this.status = NotesStatus.loading,
    this.notes = const [],
    this.query = '',
    this.categoryId,
    this.errorMessage,
  });

  final NotesStatus status;
  final List<Note> notes;
  final String query;
  final String? categoryId;
  final String? errorMessage;

  bool get isSearching => query.trim().isNotEmpty;

  bool get isEmpty => status == NotesStatus.ready && notes.isEmpty;

  NotesState copyWith({
    NotesStatus? status,
    List<Note>? notes,
    String? query,
    String? categoryId,
    bool clearCategory = false,
    String? errorMessage,
  }) {
    return NotesState(
      status: status ?? this.status,
      notes: notes ?? this.notes,
      query: query ?? this.query,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, notes, query, categoryId, errorMessage];
}
