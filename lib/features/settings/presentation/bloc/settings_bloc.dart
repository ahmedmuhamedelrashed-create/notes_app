import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import 'settings_event.dart';
import 'settings_state.dart';

/// App-level settings: theme mode, language and whether a PIN exists. The
/// widget tree reads this bloc for `MaterialApp.themeMode` and `locale`.
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc({required SettingsRepository repository})
    : _repository = repository,
      super(const SettingsState()) {
    on<SettingsSubscriptionRequested>(_onSubscriptionRequested);
    on<SettingsThemeModeChanged>(_onThemeModeChanged);
    on<SettingsLanguageChanged>(_onLanguageChanged);
    on<SettingsUpdated>(_onUpdated);
  }

  final SettingsRepository _repository;
  StreamSubscription<AppSettings>? _subscription;

  void _onSubscriptionRequested(
    SettingsSubscriptionRequested event,
    Emitter<SettingsState> emit,
  ) {
    _subscription?.cancel();
    _subscription = _repository.watch().listen((settings) {
      if (!isClosed) add(SettingsUpdated(settings));
    });
  }

  Future<void> _onThemeModeChanged(
    SettingsThemeModeChanged event,
    Emitter<SettingsState> emit,
  ) async {
    await _repository.setThemeMode(event.mode);
  }

  Future<void> _onLanguageChanged(
    SettingsLanguageChanged event,
    Emitter<SettingsState> emit,
  ) async {
    await _repository.setLanguage(event.languageCode);
  }

  void _onUpdated(SettingsUpdated event, Emitter<SettingsState> emit) {
    emit(SettingsState(settings: event.settings, isLoaded: true));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
