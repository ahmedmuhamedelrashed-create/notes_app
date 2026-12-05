import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:notes_app/app/app.dart';
import 'package:notes_app/core/config/app_config.dart';
import 'package:notes_app/core/di/injector.dart';
import 'package:notes_app/core/database/app_database.dart';

import 'helpers/fakes.dart';
import 'helpers/test_database.dart';

/// Boots the real app: real DI graph, real router, real blocs, in-memory
/// database, sync unconfigured. This is the closest thing to launching the app
/// that runs without a device.
void main() {
  late AppDatabase database;

  setUpAll(() async {
    await initializeDateFormatting();
  });

  setUp(() async {
    database = createTestDatabase();
    await configureDependencies(
      config: const AppConfig(syncBaseUrl: '', syncApiKey: ''),
      database: database,
      connectivity: FakeConnectivity(),
    );
  });

  tearDown(() async {
    await sl.reset();
  });

  testWidgets('boots to the notes list in English', (tester) async {
    await tester.pumpWidget(NotesApp(router: sl<GoRouter>()));
    await tester.pumpAndSettle();

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('No notes yet'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);

    // Unmount inside the test so drift's stream-close timers are flushed
    // before the framework checks for pending timers.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
