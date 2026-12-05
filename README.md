# Notes App

An offline-first notes app built as practice material: create, edit and delete notes, search, categories, pinning, a PIN lock per note, light/dark themes, English/Arabic with an in-app switch, and a sync layer that pushes and pulls whenever the device is online.

The local database is the source of truth. Every screen reads from SQLite; the sync layer only reconciles rows into it. Sync is fully implemented against a documented HTTP contract, but **no backend was created for this project** and it has never run against a real server. See [What was verified](#what-was-verified).

## Stack

| Concern | Choice |
| --- | --- |
| UI | Flutter, Material 3, light and dark themes |
| State | `flutter_bloc` |
| DI | `get_it` |
| Routing | `go_router` |
| Local storage | `drift` (SQLite) |
| HTTP | `dio` |
| Connectivity | `connectivity_plus` |
| Localization | hand-written `AppLocalizations` with an EN/AR delegate |

## Requirements

- Flutter 3.35 or newer (developed and verified on Flutter 3.50.1 / Dart 3.14.0)
- Android Studio / Xcode for running on a device or emulator

## Run

```bash
flutter pub get
dart run build_runner build          # regenerates lib/**/*.g.dart (already committed)
flutter run
```

Checks:

```bash
flutter analyze
flutter test
```

The generated drift files (`*.g.dart`) are committed, so `build_runner` is only needed after a schema or DAO change.

## Sync configuration

Sync is off unless a server URL is supplied at build time:

```bash
flutter run \
  --dart-define=SYNC_BASE_URL=https://api.example.com/v1 \
  --dart-define=SYNC_API_KEY=dev-token
```

With no `SYNC_BASE_URL` the app runs fully offline: the notes list works, the sync icon and the settings screen say that sync is not configured, and nothing throws. The contract a server has to implement is in [docs/sync.md](docs/sync.md).

## Project layout

```
lib/
  app/                     app widget, router, theme
  core/                    config, DI, database, connectivity, l10n, lock, utils
  features/
    notes/                 domain / data / presentation
    categories/            domain / data / presentation
    settings/              domain / data / presentation
    sync/                  domain / data / presentation
test/
  helpers/                 in-memory database and fakes
  core/ features/ widget/  unit, bloc and widget tests
docs/
  architecture.md          layers, DI, routing, state conventions
  database.md              tables, DAOs, migrations, soft delete
  sync.md                  protocol, algorithm, conflicts, what a server needs
  data-flow.md             one section per feature, screen to SQLite
```

## What was verified

Verified in this build environment (Linux, Flutter 3.50.1, no Android SDK, no Xcode):

- `flutter analyze`: no issues.
- `flutter test`: 41 tests pass (repository and search against a real in-memory SQLite, sync merge rules against a fake API, both blocs, widget tests for the notes list, and a smoke test that boots the real app through the real DI graph and router).

Not verified, and why:

- **No device build and no run on a device or emulator.** The environment has no Android SDK and no iOS toolchain: `flutter build apk` and `flutter build bundle` both stop at the missing Android SDK, so the app was never launched. Layout, RTL rendering and gesture behaviour have not been seen on a screen; the smoke test only proves the tree builds and the first frame renders.
- **Sync never touched a real server.** There is no backend. `SyncService` is covered by tests against a fake `SyncApi`; the Dio implementation (`DioSyncApi`) compiles but its request/response handling has never run against an HTTP endpoint.
- **No integration test of `DioSyncApi`** (no mock server was set up). The JSON shapes are pinned by unit tests on `SyncRequest`/`SyncResponse`.
- **Desktop is not configured.** `android/`, `ios/` and `web/` exist. The web build uses WASM SQLite (`web/sqlite3.wasm` and `web/drift_worker.js`, taken from the drift 2.35.4 release) and has only been run in a browser as a deployed build, not covered by tests.

## Notes on choices

- No use-case classes between blocs and repositories. See [docs/architecture.md](docs/architecture.md#why-no-use-case-classes).
- `package:flutter/material.dart` is deprecated on Flutter 3.47+ in favour of the `material_ui` package. The classic import is kept so the project also builds on current stable releases; `analysis_options.yaml` silences that one deprecation and nothing else.
- The PIN is stored as a salted SHA-256 hash in the settings row. It protects against someone reading the database file, not against a rooted device; the OS keychain is the next step if that matters.
