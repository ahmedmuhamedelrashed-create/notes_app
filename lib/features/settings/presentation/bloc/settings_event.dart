import 'package:equatable/equatable.dart';

import '../../domain/entities/app_settings.dart';

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

final class SettingsSubscriptionRequested extends SettingsEvent {
  const SettingsSubscriptionRequested();
}

final class SettingsThemeModeChanged extends SettingsEvent {
  const SettingsThemeModeChanged(this.mode);

  final AppThemeMode mode;

  @override
  List<Object?> get props => [mode];
}

final class SettingsLanguageChanged extends SettingsEvent {
  const SettingsLanguageChanged(this.languageCode);

  final String languageCode;

  @override
  List<Object?> get props => [languageCode];
}

final class SettingsUpdated extends SettingsEvent {
  const SettingsUpdated(this.settings);

  final AppSettings settings;

  @override
  List<Object?> get props => [settings];
}
