import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/lock/pin_flows.dart';
import '../../../../core/utils/date_labels.dart';
import '../../../settings/domain/entities/app_settings.dart';
import '../../../settings/domain/repositories/settings_repository.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../settings/presentation/bloc/settings_event.dart';
import '../../../settings/presentation/bloc/settings_state.dart';
import '../../../sync/presentation/bloc/sync_bloc.dart';
import '../../../sync/presentation/bloc/sync_event.dart';
import '../../../sync/presentation/bloc/sync_state.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _SectionTitle(l10n.appearance),
          BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, state) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<AppThemeMode>(
                segments: [
                  ButtonSegment(
                    value: AppThemeMode.system,
                    label: Text(l10n.themeSystem),
                    icon: const Icon(Icons.brightness_auto_outlined),
                  ),
                  ButtonSegment(
                    value: AppThemeMode.light,
                    label: Text(l10n.themeLight),
                    icon: const Icon(Icons.light_mode_outlined),
                  ),
                  ButtonSegment(
                    value: AppThemeMode.dark,
                    label: Text(l10n.themeDark),
                    icon: const Icon(Icons.dark_mode_outlined),
                  ),
                ],
                selected: {state.settings.themeMode},
                onSelectionChanged: (selection) => context.read<SettingsBloc>().add(
                  SettingsThemeModeChanged(selection.first),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _SectionTitle(l10n.language),
          BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, state) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'en', label: Text(l10n.english)),
                  ButtonSegment(value: 'ar', label: Text(l10n.arabic)),
                ],
                selected: {state.settings.languageCode},
                onSelectionChanged: (selection) => context.read<SettingsBloc>().add(
                  SettingsLanguageChanged(selection.first),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _SectionTitle(l10n.security),
          const _SecuritySection(),
          const SizedBox(height: 16),
          _SectionTitle(l10n.sync),
          const _SyncSection(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _SecuritySection extends StatelessWidget {
  const _SecuritySection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settingsRepository = sl<SettingsRepository>();
    final pinFlows = sl<PinFlows>();

    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final hasPin = state.settings.hasPin;
        return Column(
          children: [
            ListTile(
              leading: const Icon(Icons.pin_outlined),
              title: Text(hasPin ? l10n.changePin : l10n.setPin),
              subtitle: Text(hasPin ? l10n.lockedNoteBody : l10n.pinCreateBody),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final created = await pinFlows.createPin(context, l10n);
                if (!context.mounted || !created) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.pinSaved)),
                );
              },
            ),
            if (hasPin)
              ListTile(
                leading: const Icon(Icons.lock_open_outlined),
                title: Text(l10n.removePin),
                onTap: () async {
                  final verified = await pinFlows.verifyPin(context, l10n);
                  if (!verified) return;
                  await settingsRepository.clearPin();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.pinRemoved)),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

class _SyncSection extends StatelessWidget {
  const _SyncSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<SyncBloc, SyncState>(
      builder: (context, state) {
        final subtitle = switch (state.status) {
          SyncStatus.syncing => l10n.syncInProgress,
          SyncStatus.success => l10n.syncSucceeded,
          SyncStatus.failure => state.message ?? l10n.syncFailed,
          SyncStatus.offline => l10n.syncOffline,
          SyncStatus.disabled => l10n.syncNotConfigured,
          SyncStatus.idle => l10n.syncNever,
        };
        final lastSync = state.lastSyncedAt;
        return Column(
          children: [
            ListTile(
              leading: const Icon(Icons.cloud_sync_outlined),
              title: Text(l10n.sync),
              subtitle: Text(subtitle),
              trailing: TextButton(
                onPressed: state.isSyncing
                    ? null
                    : () => context.read<SyncBloc>().add(const SyncRequested()),
                child: Text(l10n.syncNow),
              ),
            ),
            if (lastSync != null)
              ListTile(
                leading: const Icon(Icons.schedule),
                title: Text(l10n.lastSync),
                subtitle: Text(formatDateTime(lastSync, l10n.languageCode)),
              ),
          ],
        );
      },
    );
  }
}
