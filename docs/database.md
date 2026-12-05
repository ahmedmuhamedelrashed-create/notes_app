# Local database layer

Drift (SQLite) is the app's source of truth. Screens subscribe to queries, so a write anywhere updates every open view without manual refresh.

Files:

```
lib/core/database/
  app_database.dart        @DriftDatabase, migration strategy, seeding
  app_database.g.dart      generated (committed)
  tables/notes_table.dart
  tables/categories_table.dart
  tables/app_settings_table.dart
  daos/notes_dao.dart      every query and write for notes
  daos/categories_dao.dart
  daos/settings_dao.dart
  seed/default_categories.dart
```

## Tables

### `notes`

| Column | Type | Notes |
| --- | --- | --- |
| `id` | TEXT PK | UUID v4, generated on the device so a note exists before any server does |
| `title` | TEXT | default `''` |
| `body` | TEXT | default `''` |
| `category_id` | TEXT NULL | FK → `categories.id`, `ON DELETE SET NULL` |
| `is_pinned` | BOOL | default false; pinned notes sort first |
| `is_locked` | BOOL | default false; content requires the PIN to be revealed |
| `deleted_at` | DATETIME NULL | tombstone for soft delete |
| `created_at` | DATETIME | |
| `updated_at` | DATETIME | set by the repository on every local write |
| `is_dirty` | BOOL | true while the row has changes the server has not acknowledged |
| `server_updated_at` | DATETIME NULL | last server stamp for this note |
| `sync_error` | TEXT NULL | last push failure, cleared on the next success |

### `categories`

`id` (PK), `name`, `default_key` (NULL for user-created categories), `created_at`.

### `app_settings`

One row, `id = 1`: `theme_mode`, `locale_code`, `pin_hash`, `pin_salt`, `sync_cursor`, `last_synced_at`. Preferences and the PIN verifier live here so there is one storage dependency and one migration path.

## Dates are stored as text

`build.yaml` sets `store_date_time_values_as_text: true`, so drift writes ISO-8601 strings. SQLite's default is integer Unix seconds, which throws away milliseconds. The sync merge compares `updatedAt` across devices with last-write-wins, and second-level ties would silently drop edits. The generated `options` getter on `AppDatabase` is what applies this.

## Migrations

`schemaVersion` is 1. `onCreate` creates all tables, seeds the three built-in categories and inserts the settings row. `beforeOpen` runs `PRAGMA foreign_keys = ON` — SQLite has it off by default, and the `notes.category_id` reference depends on it.

To change the schema:

1. Add the column or table in `lib/core/database/tables/`.
2. Bump `schemaVersion` in `app_database.dart`.
3. Add a guarded step in `onUpgrade`, e.g. `if (from < 2) await m.addColumn(notesTable, notesTable.archivedAt);`
4. `dart run build_runner build`.

## DAOs

All SQL lives in the DAOs; repositories never build queries.

`NotesDao`:

| Method | Query |
| --- | --- |
| `watchVisibleNotes({query, categoryId})` | `WHERE deleted_at IS NULL`, optional `LIKE '%q%'` on title or body, optional category, `ORDER BY is_pinned DESC, updated_at DESC` |
| `watchById` / `findById` | by primary key |
| `dirtyNotes()` | `WHERE is_dirty = 1` — the sync outbox |
| `saveLocal(companion, updatedAt)` | `insertOnConflictUpdate`, always setting `updated_at` and `is_dirty = 1` |
| `setPinned` / `setLocked` | targeted update, marks dirty |
| `softDelete(id, now)` | sets `deleted_at`, `updated_at`, `is_dirty`, clears `is_pinned` |
| `markSynced(ids, serverTime)` | clears `is_dirty` and `sync_error`, stores `server_updated_at` |
| `markSyncFailed(ids, message)` | stores `sync_error`, leaves `is_dirty` |
| `purgeDeleted(ids)` | hard delete of tombstones the server has accepted |
| `hardDelete(id)` | used when the server reports a deletion |

Search notes:

- `LIKE` folds case for ASCII, which is what English search needs. Arabic has no case, so it matches exactly.
- There is no FTS table. At this size a `LIKE` scan over a local table is instant; FTS5 is the next step when note counts or search features grow.
- `%` and `_` in the query are not escaped. Documented limitation, not a security issue for a local database.

## Why soft delete

A deleted note must reach the server, and the server has to be able to tell other devices that it is gone. `delete()` therefore writes a tombstone (`deleted_at`) and marks it dirty. `SyncService` purges the row after the server accepts the push, or when the server sends a tombstone for a row this device still has.

## Testing the database layer

`test/helpers/test_database.dart` builds `AppDatabase(NativeDatabase.memory())`. Same schema, same seeding, same migrations, thrown away after each test. Repository and sync tests use it, so the SQL itself is covered — not a fake in-memory map.
