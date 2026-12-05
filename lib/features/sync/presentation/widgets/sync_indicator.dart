import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../bloc/sync_bloc.dart';
import '../bloc/sync_event.dart';
import '../bloc/sync_state.dart';

/// Cloud icon in the notes app bar: shows the last sync outcome and triggers a
/// sync when tapped.
class SyncIndicator extends StatelessWidget {
  const SyncIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<SyncBloc, SyncState>(
      builder: (context, state) {
        if (state.isSyncing) {
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }

        final (icon, label) = switch (state.status) {
          SyncStatus.success => (Icons.cloud_done_outlined, l10n.syncSucceeded),
          SyncStatus.failure => (Icons.cloud_off, l10n.syncFailed),
          SyncStatus.offline => (Icons.cloud_queue, l10n.syncOffline),
          SyncStatus.disabled => (Icons.cloud_off_outlined, l10n.syncNotConfigured),
          _ => (Icons.cloud_outlined, l10n.syncNow),
        };

        return IconButton(
          tooltip: label,
          icon: Icon(icon),
          onPressed: () => context.read<SyncBloc>().add(const SyncRequested()),
        );
      },
    );
  }
}
