import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/app.dart';
import 'core/di/injector.dart';
import 'features/settings/domain/repositories/settings_repository.dart';
import 'features/settings/presentation/bloc/settings_bloc.dart';
import 'features/settings/presentation/bloc/settings_event.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Date symbols for both languages, so date labels are correct before the
  // first localized frame.
  await initializeDateFormatting();

  await configureDependencies();

  // Seed the settings bloc with the stored row so the first frame already has
  // the right language and theme instead of flashing the defaults.
  final settings = await sl<SettingsRepository>().read();
  sl<SettingsBloc>().add(SettingsUpdated(settings));

  runApp(NotesApp(router: sl<GoRouter>()));
}
