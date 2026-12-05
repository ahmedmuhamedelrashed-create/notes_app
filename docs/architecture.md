# Architecture

Feature-first, three layers per feature. The rule is one-directional dependencies: presentation → domain ← data.

```
lib/
  app/
    app.dart                 NotesApp: provides app-level blocs, owns MaterialApp.router
    router/app_router.dart   GoRouter: '/', '/note/:id', '/settings'
    theme/app_theme.dart     Material 3 light/dark, one seed colour
  core/
    config/app_config.dart         build-time config (sync URL, API key)
    connectivity/                  ConnectivityService interface + plugin impl
    database/                      drift database, tables, DAOs, seed data
    di/injector.dart               get_it graph
    l10n/                          AppLocalizations + EN/AR implementations
    lock/                          PinHasher, PinFlows (PIN dialogs)
    utils/date_labels.dart         localized timestamps
  features/
    notes/         domain: Note, NotesRepository
                   data:   NotesLocalDataSource, NotesRepositoryImpl, mappers
                   presentation: NotesBloc, NoteEditorBloc, pages, widgets
    categories/    same three layers
    settings/      same three layers
    sync/          domain: SyncResult, SyncRepository
                   data:   SyncApi (interface), DioSyncApi, SyncService, payloads
                   presentation: SyncBloc, SyncIndicator
```

## Layer rules

**domain** holds entities and repository interfaces. It imports `equatable` and nothing else from the app. It knows nothing about drift, Dio, or widgets. `Note` and `Category` are the only shapes the rest of the app uses.

**data** implements the domain interfaces. This is the only layer that imports `drift`, `dio`, and JSON. Two kinds of class:

- *Data sources* wrap one storage or transport: `NotesLocalDataSource` over `NotesDao`, `DioSyncApi` over `Dio`. They translate rows and JSON into entities.
- *Repositories* apply app rules to a data source: stamp `updatedAt`, mark rows dirty, soft-delete instead of removing. `SyncService` is a repository that composes the notes data source, the settings repository, the API and connectivity.

**presentation** holds blocs, pages and widgets. It talks to domain interfaces only, never to `AppDatabase` or `Dio`.

## Why no use-case classes

There is no `usecases/` folder. For this app size a use case would be a class with one method that forwards to a repository, and every bloc would carry an extra dependency to reach the same behaviour. The rules that would live there (timestamps, dirty flags, tombstone handling) live in the repositories instead, which is the same place they are tested.

Add use cases when a rule has to be shared by several blocs, or when a screen needs to coordinate more than one repository in a way that does not belong to either.

## State management

`flutter_bloc`, one bloc per screen concern:

| Bloc | Lifetime | Owns |
| --- | --- | --- |
| `NotesBloc` | app singleton | the notes list, search text, category filter |
| `NoteEditorBloc` | per route (factory) | one note's draft, save, lock, delete |
| `CategoriesBloc` | app singleton | category list |
| `SettingsBloc` | app singleton | theme mode, language, PIN presence |
| `SyncBloc` | app singleton | sync status, connectivity triggers |

Conventions:

- Events are `sealed` classes in `*_event.dart`. States are immutable classes with `copyWith` and `Equatable`.
- Blocs never emit from outside an event handler. Where a bloc subscribes to a stream (`NotesBloc`, `CategoriesBloc`, `SettingsBloc`) the stream pushes an internal event (`NotesStreamUpdated`) back into the bloc.
- `NotesBloc` restarts its database query when the search text changes, after a 250 ms debounce. Typing is not a SQLite query per keystroke.
- `NoteEditorBloc` writes the note 400 ms after the last edit and exposes `saveNow()` so the page can flush before it pops. `saveNow` completes when the write is done.
- App-level blocs are `get_it` singletons provided with `BlocProvider.value` in `NotesApp`, so route changes never recreate them.

## Dependency injection

`configureDependencies()` in `core/di/injector.dart` builds the graph in one place, in this order: config → database → data sources → repositories → sync → UI helpers → blocs → router. Everything is a lazy singleton except `NoteEditorBloc`, which is a factory.

The function takes optional `database`, `syncApi` and `connectivity` arguments. That is the seam tests use: pass `AppDatabase(NativeDatabase.memory())` and a fake API, and the rest of the graph is the production one.

## Routing

`go_router` with three flat routes:

| Path | Screen |
| --- | --- |
| `/` | notes list |
| `/note/:id` | editor; the literal `new` opens a blank note |
| `/settings` | settings |

No shell route: the app has one root screen and two pushed screens, so a shell would add nesting without saving anything.

## Localization and RTL

`AppLocalizations` is a hand-written abstract class with a getter per string and two implementations, `AppLocalizationsEn` and `AppLocalizationsAr`. `AppLocalizations.delegate` resolves the locale; `MaterialApp.router` is given `supportedLocales: [en, ar]` plus the three Flutter global delegates, so Material widgets and text direction follow the locale automatically. Arabic flips the layout to RTL with no extra code.

The language switch writes `localeCode` to the settings row; `SettingsBloc` emits, `NotesApp` rebuilds `MaterialApp.router` with the new `locale`.

Built-in categories store a localization key (`defaultKey`) instead of a name, so "Work" becomes "عمل" when the language changes. User-created categories keep whatever name they were given.

## Theming

One seed colour (`AppTheme.seedColor`) drives both `ColorScheme.fromSeed(brightness: light/dark)` variants. Theme mode (`system`/`light`/`dark`) is stored in the settings row and read by `SettingsBloc`.

## Errors

The domain and data layers throw only for programming errors. Expected failures are values:

- Sync returns `SyncResult` with an outcome (`success`, `offline`, `disabled`, `failed`) and a message; the bloc turns it into UI state.
- `SyncApiException` carries the human-readable reason from `DioSyncApi` (timeout, HTTP status, bad JSON) and is caught in `SyncService`, which stores the message on the row.
- A failing database stream surfaces as `NotesStatus.failure` with the error text.
