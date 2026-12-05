import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import '../core/di/injector.dart';
import '../core/l10n/app_localizations.dart';
import '../features/categories/presentation/bloc/categories_bloc.dart';
import '../features/categories/presentation/bloc/categories_event.dart';
import '../features/notes/presentation/bloc/notes_bloc.dart';
import '../features/notes/presentation/bloc/notes_event.dart';
import '../features/settings/domain/entities/app_settings.dart';
import '../features/settings/presentation/bloc/settings_bloc.dart';
import '../features/settings/presentation/bloc/settings_event.dart';
import '../features/settings/presentation/bloc/settings_state.dart';
import '../features/sync/presentation/bloc/sync_bloc.dart';
import '../features/sync/presentation/bloc/sync_event.dart';
import 'theme/app_theme.dart';

/// App-level blocs are singletons from the injector and provided with
/// `BlocProvider.value`, so navigating between routes never recreates them.
class NotesApp extends StatelessWidget {
  const NotesApp({required this.router, super.key});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingsBloc>.value(
          value: sl<SettingsBloc>()..add(const SettingsSubscriptionRequested()),
        ),
        BlocProvider<NotesBloc>.value(
          value: sl<NotesBloc>()..add(const NotesSubscriptionRequested()),
        ),
        BlocProvider<CategoriesBloc>.value(
          value: sl<CategoriesBloc>()..add(const CategoriesSubscriptionRequested()),
        ),
        BlocProvider<SyncBloc>.value(value: sl<SyncBloc>()..add(const SyncStarted())),
      ],
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            routerConfig: router,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: _themeMode(state.settings.themeMode),
            locale: Locale(state.settings.languageCode),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
          );
        },
      ),
    );
  }

  ThemeMode _themeMode(AppThemeMode mode) {
    return switch (mode) {
      AppThemeMode.system => ThemeMode.system,
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
    };
  }
}
