import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/lock/pin_flows.dart';
import '../../../categories/presentation/bloc/categories_bloc.dart';
import '../../../categories/presentation/bloc/categories_state.dart';
import '../../../categories/presentation/widgets/category_labels.dart';
import '../bloc/note_editor_bloc.dart';
import '../bloc/note_editor_event.dart';
import '../bloc/note_editor_state.dart';

/// [noteId] null creates a note that is written on the first save.
class NoteEditorPage extends StatelessWidget {
  const NoteEditorPage({required this.noteId, super.key});

  final String? noteId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<NoteEditorBloc>(
      create: (_) => sl<NoteEditorBloc>()..add(NoteEditorStarted(noteId)),
      child: const _NoteEditorView(),
    );
  }
}

class _NoteEditorView extends StatefulWidget {
  const _NoteEditorView();

  @override
  State<_NoteEditorView> createState() => _NoteEditorViewState();
}

class _NoteEditorViewState extends State<_NoteEditorView> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  bool _controllersReady = false;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  /// The controllers are filled once, when the note content first becomes
  /// available, so later state changes never fight with the user's cursor.
  void _fillControllersOnce(NoteEditorState state) {
    if (_controllersReady || !state.isRevealed) return;
    _titleController.text = state.title;
    _bodyController.text = state.body;
    _controllersReady = true;
  }

  Future<void> _toggleLock(NoteEditorState state) async {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<NoteEditorBloc>();
    final pinFlows = sl<PinFlows>();

    if (state.isLocked) {
      final pin = await pinFlows.askPin(context, l10n, title: l10n.pinTitle);
      if (pin == null) return;
      bloc.add(NoteEditorLockDisabled(pin));
      return;
    }

    final hasPin = await pinFlows.ensurePin(context, l10n);
    if (!hasPin) return;
    bloc.add(const NoteEditorLockEnabled());
  }

  Future<void> _delete() async {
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
    if (confirmed != true || !mounted) return;
    context.read<NoteEditorBloc>().add(const NoteEditorDeleted());
  }

  Future<void> _unlock() async {
    final l10n = AppLocalizations.of(context);
    final pin = await sl<PinFlows>().askPin(context, l10n, title: l10n.pinTitle);
    if (pin == null || !mounted) return;
    context.read<NoteEditorBloc>().add(NoteEditorUnlockRequested(pin));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BlocListener<NoteEditorBloc, NoteEditorState>(
      listenWhen: (previous, current) =>
          (current.isDeleted && !previous.isDeleted) ||
          (current.pinRejected && !previous.pinRejected),
      listener: (context, state) {
        if (state.isDeleted) {
          Navigator.of(context).pop();
          return;
        }
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.pinWrong)));
      },
      child: BlocBuilder<NoteEditorBloc, NoteEditorState>(
        builder: (context, state) {
          if (state.status == NoteEditorStatus.loading) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (state.status == NoteEditorStatus.failure) {
            return Scaffold(
              appBar: AppBar(),
              body: Center(child: Text(state.errorMessage ?? l10n.errorGeneric)),
            );
          }
          if (!state.isRevealed) {
            return _LockedNoteView(onUnlock: _unlock);
          }

          _fillControllersOnce(state);
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) async {
              if (didPop) return;
              await context.read<NoteEditorBloc>().saveNow();
              if (context.mounted) Navigator.of(context).pop();
            },
            child: Scaffold(
              appBar: AppBar(
                actions: [
                  IconButton(
                    tooltip: state.isLocked ? l10n.removeLock : l10n.lock,
                    icon: Icon(state.isLocked ? Icons.lock : Icons.lock_open_outlined),
                    onPressed: () => _toggleLock(state),
                  ),
                  IconButton(
                    tooltip: l10n.delete,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: _delete,
                  ),
                ],
              ),
              body: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _titleController,
                        onChanged: (value) =>
                            context.read<NoteEditorBloc>().add(NoteEditorTitleChanged(value)),
                        style: Theme.of(context).textTheme.headlineSmall,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(hintText: l10n.titleHint),
                      ),
                      const SizedBox(height: 8),
                      BlocBuilder<CategoriesBloc, CategoriesState>(
                        builder: (context, categories) => Wrap(
                          spacing: 8,
                          children: [
                            FilterChip(
                              label: Text(l10n.noCategory),
                              selected: state.categoryId == null,
                              onSelected: (_) => context.read<NoteEditorBloc>().add(
                                const NoteEditorCategoryChanged(null),
                              ),
                            ),
                            for (final category in categories.categories)
                              FilterChip(
                                label: Text(categoryLabel(l10n, category)),
                                selected: state.categoryId == category.id,
                                onSelected: (_) => context.read<NoteEditorBloc>().add(
                                  NoteEditorCategoryChanged(category.id),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: TextField(
                          controller: _bodyController,
                          onChanged: (value) =>
                              context.read<NoteEditorBloc>().add(NoteEditorBodyChanged(value)),
                          maxLines: null,
                          expands: true,
                          textAlignVertical: TextAlignVertical.top,
                          keyboardType: TextInputType.multiline,
                          decoration: InputDecoration(hintText: l10n.bodyHint),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LockedNoteView extends StatelessWidget {
  const _LockedNoteView({required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline, size: 48, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text(l10n.lockedNoteTitle, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(
                l10n.lockedNoteBody,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onUnlock,
                icon: const Icon(Icons.key_outlined),
                label: Text(l10n.unlockNote),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
