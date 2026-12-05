import 'package:drift/native.dart';
import 'package:notes_app/core/database/app_database.dart';

/// In-memory database with the same schema and migrations as the app, so the
/// data and sync tests exercise real SQL instead of a fake store.
AppDatabase createTestDatabase() => AppDatabase(NativeDatabase.memory());
