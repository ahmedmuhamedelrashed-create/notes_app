import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:notes_app/core/l10n/app_localizations.dart';
import 'package:notes_app/features/categories/presentation/bloc/categories_bloc.dart';
import 'package:notes_app/features/categories/presentation/bloc/categories_event.dart';
import 'package:notes_app/features/notes/domain/entities/note.dart';
import 'package:notes_app/features/notes/presentation/bloc/notes_bloc.dart';
import 'package:notes_app/features/notes/presentation/bloc/notes_event.dart';
import 'package:notes_app/features/notes/presentation/pages/notes_page.dart';
import 'package:notes_app/features/sync/presentation/bloc/sync_bloc.dart';
import 'package:notes_app/features/sync/presentation/bloc/sync_event.dart';

import '../helpers/fakes.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  Note buildNote({
    String id = 'note-1',
    String title = 'Groceries',
    String body = 'milk and bread',
    String? categoryId,
    bool isLocked = false,
  }) {
    return Note(
      id: id,
      title: title,
      body: body,
      categoryId: categoryId,
      isLocked: isLocked,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    );
  }

  Widget wrap(Widget child, {required FakeNotesRepository notes}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<NotesBloc>(
          create: (_) => NotesBloc(
            repository: notes,
            searchDebounce: const Duration(milliseconds: 10),
          )..add(const NotesSubscriptionRequested()),
        ),
        BlocProvider<CategoriesBloc>(
          create: (_) => CategoriesBloc(repository: FakeCategoriesRepository())
            ..add(const CategoriesSubscriptionRequested()),
        ),
        BlocProvider<SyncBloc>(
          create: (_) => SyncBloc(
            sync: FakeSyncRepository(isConfigured: false),
            connectivity: FakeConnectivity(),
          )..add(const SyncStarted()),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: child,
      ),
    );
  }

  testWidgets('lists saved notes with their category', (tester) async {
    final notes = FakeNotesRepository([buildNote(categoryId: 'cat_personal')]);

    await tester.pumpWidget(wrap(const NotesPage(), notes: notes));
    await tester.pumpAndSettle();

    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Personal'), findsWidgets);
  });

  testWidgets('search narrows the list and shows the empty state', (tester) async {
    final notes = FakeNotesRepository([buildNote()]);

    await tester.pumpWidget(wrap(const NotesPage(), notes: notes));
    await tester.pumpAndSettle();
    expect(find.text('Groceries'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'zzz');
    await tester.pumpAndSettle();

    expect(find.text('Groceries'), findsNothing);
    expect(find.text('Nothing found'), findsOneWidget);
  });

  testWidgets('a locked note hides its body', (tester) async {
    final notes = FakeNotesRepository([
      buildNote(title: 'Secret', body: 'top secret text', isLocked: true),
    ]);

    await tester.pumpWidget(wrap(const NotesPage(), notes: notes));
    await tester.pumpAndSettle();

    expect(find.text('Secret'), findsOneWidget);
    expect(find.text('top secret text'), findsNothing);
    expect(find.text('Locked'), findsOneWidget);
  });

  testWidgets('shows the empty state on a fresh database', (tester) async {
    final notes = FakeNotesRepository();

    await tester.pumpWidget(wrap(const NotesPage(), notes: notes));
    await tester.pumpAndSettle();

    expect(find.text('No notes yet'), findsOneWidget);
  });
}
