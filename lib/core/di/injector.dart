import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_router.dart';
import '../../features/categories/data/datasources/categories_local_data_source.dart';
import '../../features/categories/data/repositories/categories_repository_impl.dart';
import '../../features/categories/domain/repositories/categories_repository.dart';
import '../../features/categories/presentation/bloc/categories_bloc.dart';
import '../../features/notes/data/datasources/notes_local_data_source.dart';
import '../../features/notes/data/repositories/notes_repository_impl.dart';
import '../../features/notes/domain/repositories/notes_repository.dart';
import '../../features/notes/presentation/bloc/note_editor_bloc.dart';
import '../../features/notes/presentation/bloc/notes_bloc.dart';
import '../../features/settings/data/datasources/settings_local_data_source.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../features/sync/data/datasources/dio_sync_api.dart';
import '../../features/sync/data/datasources/sync_api.dart';
import '../../features/sync/data/repositories/sync_service.dart';
import '../../features/sync/domain/repositories/sync_repository.dart';
import '../../features/sync/presentation/bloc/sync_bloc.dart';
import '../config/app_config.dart';
import '../connectivity/connectivity_service.dart';
import '../database/app_database.dart';
import '../lock/pin_flows.dart';

final GetIt sl = GetIt.instance;

/// Wires the object graph once at startup.
///
/// The optional arguments exist for tests: they swap the database, the network
/// and connectivity without touching anything else.
Future<void> configureDependencies({
  AppConfig config = AppConfig.fromEnvironment,
  AppDatabase? database,
  SyncApi? syncApi,
  ConnectivityService? connectivity,
}) async {
  await sl.reset();

  sl.registerSingleton<AppConfig>(config);
  sl.registerSingleton<AppDatabase>(
    database ?? AppDatabase.open(),
    dispose: (db) => db.close(),
  );

  // Data sources
  sl.registerLazySingleton<NotesLocalDataSource>(
    () => NotesLocalDataSource(sl<AppDatabase>().notesDao),
  );
  sl.registerLazySingleton<CategoriesLocalDataSource>(
    () => CategoriesLocalDataSource(sl<AppDatabase>().categoriesDao),
  );
  sl.registerLazySingleton<SettingsLocalDataSource>(
    () => SettingsLocalDataSource(sl<AppDatabase>().settingsDao),
  );

  // Repositories
  sl.registerLazySingleton<NotesRepository>(() => NotesRepositoryImpl(local: sl()));
  sl.registerLazySingleton<CategoriesRepository>(
    () => CategoriesRepositoryImpl(local: sl()),
  );
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(local: sl()),
  );

  // Sync: the API is a placeholder until SYNC_BASE_URL points at a real server.
  sl.registerLazySingleton<ConnectivityService>(
    () => connectivity ?? ConnectivityPlusService(),
  );
  sl.registerLazySingleton<SyncApi>(
    () => syncApi ??
        (config.syncEnabled ? DioSyncApi.fromConfig(config) : const UnconfiguredSyncApi()),
  );
  sl.registerLazySingleton<SyncRepository>(
    () => SyncService(
      notes: sl(),
      settings: sl(),
      api: sl(),
      connectivity: sl(),
      config: config,
    ),
  );

  // UI helpers
  sl.registerLazySingleton<PinFlows>(() => PinFlows(sl<SettingsRepository>()));
  sl.registerLazySingleton<GoRouter>(createRouter);

  // Blocs: app-level ones are singletons, the editor is per-route.
  sl.registerLazySingleton<NotesBloc>(() => NotesBloc(repository: sl()));
  sl.registerLazySingleton<CategoriesBloc>(() => CategoriesBloc(repository: sl()));
  sl.registerLazySingleton<SettingsBloc>(() => SettingsBloc(repository: sl()));
  sl.registerLazySingleton<SyncBloc>(() => SyncBloc(sync: sl(), connectivity: sl()));
  sl.registerFactory<NoteEditorBloc>(
    () => NoteEditorBloc(notes: sl(), settings: sl()),
  );
}
