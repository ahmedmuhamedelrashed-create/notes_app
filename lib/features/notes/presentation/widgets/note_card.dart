import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/utils/date_labels.dart';
import '../../domain/entities/note.dart';

class NoteCard extends StatelessWidget {
  const NoteCard({
    required this.note,
    required this.categoryName,
    required this.onTap,
    required this.onTogglePin,
    required this.onDelete,
    super.key,
  });

  final Note note;

  /// Already localized by the caller; null when the note has no category.
  final String? categoryName;

  final VoidCallback onTap;
  final VoidCallback onTogglePin;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final title = note.title.trim().isEmpty ? l10n.untitledNote : note.title.trim();

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  if (note.isPinned)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 4),
                      child: Icon(Icons.push_pin, size: 18, color: theme.colorScheme.primary),
                    ),
                  if (note.isLocked)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 4),
                      child: Icon(Icons.lock_outline, size: 18, color: theme.colorScheme.primary),
                    ),
                  _NoteMenu(
                    isPinned: note.isPinned,
                    onTogglePin: onTogglePin,
                    onDelete: onDelete,
                    l10n: l10n,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (note.isLocked)
                Row(
                  children: [
                    Icon(Icons.lock, size: 14, color: theme.colorScheme.outline),
                    const SizedBox(width: 6),
                    Text(l10n.locked, style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.outline,
                    )),
                  ],
                )
              else
                Text(
                  note.body.trim().isEmpty ? l10n.bodyHint : note.body.trim(),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  if (categoryName != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        categoryName!,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    formatNoteTimestamp(note.updatedAt, l10n.languageCode),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteMenu extends StatelessWidget {
  const _NoteMenu({
    required this.isPinned,
    required this.onTogglePin,
    required this.onDelete,
    required this.l10n,
  });

  final bool isPinned;
  final VoidCallback onTogglePin;
  final VoidCallback onDelete;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: '',
      icon: const Icon(Icons.more_vert, size: 20),
      onSelected: (value) {
        if (value == 'pin') onTogglePin();
        if (value == 'delete') onDelete();
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'pin',
          child: ListTile(
            leading: Icon(isPinned ? Icons.push_pin_outlined : Icons.push_pin),
            title: Text(isPinned ? l10n.unpin : l10n.pin),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(l10n.delete),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}
