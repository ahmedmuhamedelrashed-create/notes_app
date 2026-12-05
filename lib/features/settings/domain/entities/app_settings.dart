import 'package:equatable/equatable.dart';

enum AppThemeMode { system, light, dark }

/// Device-level preferences. One row in SQLite, exposed as an immutable value.
class AppSettings extends Equatable {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.languageCode = 'en',
    this.hasPin = false,
    this.lastSyncedAt,
  });

  final AppThemeMode themeMode;
  final String languageCode;

  /// True once a PIN exists. The hash itself never leaves the data layer.
  final bool hasPin;

  final DateTime? lastSyncedAt;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    String? languageCode,
    bool? hasPin,
    DateTime? lastSyncedAt,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      languageCode: languageCode ?? this.languageCode,
      hasPin: hasPin ?? this.hasPin,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }

  @override
  List<Object?> get props => [themeMode, languageCode, hasPin, lastSyncedAt];
}
