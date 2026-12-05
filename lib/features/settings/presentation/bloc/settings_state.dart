import 'package:equatable/equatable.dart';

import '../../domain/entities/app_settings.dart';

class SettingsState extends Equatable {
  const SettingsState({this.settings = const AppSettings(), this.isLoaded = false});

  final AppSettings settings;
  final bool isLoaded;

  @override
  List<Object?> get props => [settings, isLoaded];
}
