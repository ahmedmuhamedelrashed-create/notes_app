import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../categories/presentation/bloc/categories_bloc.dart';
import '../../../categories/presentation/bloc/categories_state.dart';
import '../../../categories/presentation/widgets/category_filter_bar.dart';
import '../../../categories/presentation/widgets/category_labels.dart';
import '../../../sync/presentation/bloc/sync_bloc.dart';
import '../../../sync/presentation/bloc/sync_event.dart';
import '../../../sync/presentation/bloc/sync_state.dart';
import '../../../sync/presentation/widgets/sync_indicator.dart';
import '../bloc/notes_bloc.dart';
import '../bloc/notes_event.dart';
import '../bloc/notes_state.dart';
import '../widgets/empty_notes_view.dart';
import '../widgets/note_card.dart';
import '../widgets/notes_search_field.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _deleteNote(BuildContext context, String id) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteNoteTitle),
        content: Text(l10n.deleteNoteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    context.read<NotesBloc>().add(NoteDeleted(id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocListener<SyncBloc, SyncState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        final message = switch (state.status) {
          SyncStatus.success => l10n.syncSucceeded,
          SyncStatus.failure => state.message ?? l10n.syncFailed,
          SyncStatus.offline => l10n.syncOffline,
          SyncStatus.disabled => l10n.syncNotConfigured,
          _ => null,
        };
        if (message == null) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.appTitle),
          actions: [
            const SyncIndicator(),
            IconButton(
              tooltip: l10n.settings,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.push('/settings'),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              NotesSearchField(
                controller: _searchController,
                onChanged: (query) => context.read<NotesBloc>().add(NotesSearchChanged(query)),
              ),
              BlocBuilder<NotesBloc, NotesState>(
                buildWhen: (previous, current) => previous.categoryId != current.categoryId,
                builder: (context, state) => CategoryFilterBar(
                  selectedId: state.categoryId,
                  onSelected: (id) => context.read<NotesBloc>().add(NotesCategoryFilterChanged(id)),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: BlocBuilder<NotesBloc, NotesState>(
                  builder: (context, state) {
                    if (state.status == NotesStatus.loading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (state.status == NotesStatus.failure) {
                      return Center(child: Text(state.errorMessage ?? l10n.errorGeneric));
                    }
                    if (state.notes.isEmpty) {
                      // Still scrollable, so pull to refresh works on an
                      // empty list too.
                      return RefreshIndicator(
                        onRefresh: () async =>
                            context.read<SyncBloc>().add(const SyncRequested()),
                        child: LayoutBuilder(
                          builder: (context, constraints) => SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(minHeight: constraints.maxHeight),
                              child: EmptyNotesView(
                                isFiltered: state.isSearching || state.categoryId != null,
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    return _NotesList(state: state, onDelete: _deleteNote);
                  },
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          tooltip: l10n.newNote,
          onPressed: () => context.push('/note/new'),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class _NotesList extends StatelessWidget {
  const _NotesList({required this.state, required this.onDelete});

  final NotesState state;
  final Future<void> Function(BuildContext context, String id) onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return RefreshIndicator(
      onRefresh: () async {
        context.read<SyncBloc>().add(const SyncRequested());
      },
      child: BlocBuilder<CategoriesBloc, CategoriesState>(
        builder: (context, categories) {
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            itemCount: state.notes.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final note = state.notes[index];
              return NoteCard(
                note: note,
                categoryName: categoryNameFor(l10n, categories.categories, note.categoryId),
                onTap: () => context.push('/note/${note.id}'),
                onTogglePin: () => context.read<NotesBloc>().add(
                  NotePinned(id: note.id, isPinned: !note.isPinned),
                ),
                onDelete: () => onDelete(context, note.id),
              );
            },
          );
        },
      ),
    );
  }
}
