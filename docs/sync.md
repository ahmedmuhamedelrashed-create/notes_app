# Sync design

Offline-first. The device is the source of truth for its own writes; the server is a merge point, not a gate. The app is fully usable with no network and with no server at all.

Files:

```
lib/features/sync/
  domain/entities/sync_result.dart        SyncOutcome + counts
  domain/repositories/sync_repository.dart
  data/models/note_payload.dart           wire shape of a note
  data/models/sync_request.dart
  data/models/sync_response.dart
  data/datasources/sync_api.dart          SyncApi interface + SyncApiException
  data/datasources/dio_sync_api.dart      POST /sync, plus UnconfiguredSyncApi
  data/repositories/sync_service.dart     the algorithm
  presentation/bloc/sync_bloc.dart        when to sync, what the UI shows
  presentation/widgets/sync_indicator.dart
```

> **Status:** this layer compiles and is unit-tested against a fake `SyncApi`. It has never run against a real server, because no backend exists for this project. Everything below describes the contract that server has to implement.

## What the local side tracks

| Field | Purpose |
| --- | --- |
| `updated_at` | device clock at the last local write; the conflict tiebreaker |
| `is_dirty` | row has changes the server has not accepted |
| `deleted_at` | tombstone: the note is deleted but the deletion still has to be sent |
| `server_updated_at` | last server stamp accepted for this row |
| `sync_error` | last push failure message |

`is_dirty` doubles as the outbox. There is no separate queue table that could fall out of step with the note itself.

## When sync runs

`SyncBloc` triggers a round trip:

1. on start, if a server is configured and the device is online;
2. when `ConnectivityService.onStatusChanged` reports the network came back;
3. when the user taps the cloud icon, pulls the notes list to refresh, or presses "Sync now" in settings.

A round trip is skipped when one is already running, when sync is not configured, or when there is no network. Saving a note does not sync immediately: the note is durable in SQLite, and the next trigger picks it up. That keeps typing responsive and avoids a request per keystroke.

## The request

```
POST {SYNC_BASE_URL}/sync
Authorization: Bearer {SYNC_API_KEY}      (only when a key was supplied)
Content-Type: application/json

{
  "cursor": "c-42",                        // null on the first call
  "changes": [
    {
      "id": "8f14e45f-...",
      "title": "Groceries",
      "body": "milk",
      "categoryId": "cat_personal",
      "isPinned": false,
      "isLocked": false,
      "createdAt": "2026-03-01T09:00:00.000Z",
      "updatedAt": "2026-03-01T12:30:00.000Z",
      "deletedAt": null
    }
  ]
}
```

`changes` holds every dirty row, tombstones included (`deletedAt` set). All timestamps are ISO-8601 UTC with milliseconds.

## The response

```
{
  "cursor": "c-43",
  "serverTime": "2026-03-01T12:30:02.000Z",
  "changes": [ /* notes changed on the server since the request cursor */ ]
}
```

Same note shape. `cursor` is opaque to the client and stored in `app_settings.sync_cursor`; the next call sends it back. `serverTime` is the server's clock at the moment it answered, and is what the client stores in `server_updated_at` for the rows it just pushed.

## The algorithm

`SyncService.syncNow()` in `lib/features/sync/data/repositories/sync_service.dart`:

1. If sync is not configured → `SyncOutcome.disabled`. If offline → `SyncOutcome.offline`. No request either way.
2. Read the dirty rows and the stored cursor.
3. One request carrying both.
4. Push side: `markSynced(ids, serverTime)` clears `is_dirty` and `sync_error` and stores `server_updated_at`. Tombstones that were pushed are purged — the server has them now.
5. Pull side: for each remote note, apply only if it is newer than the local row (see conflicts below).
6. Store the new cursor and `last_synced_at`.
7. On `SyncApiException`: store the message in `sync_error` on the dirty rows, leave them dirty, return `SyncOutcome.failed`. Local data is untouched, so the next trigger retries.

## Conflicts

Last write wins on `updatedAt`, per note:

| Local row | Remote note | Result |
| --- | --- | --- |
| absent | not deleted | insert, `is_dirty = false` |
| absent | deleted | ignore (nothing to delete) |
| dirty, newer | older | keep local; it will be pushed next round |
| any, older | newer, not deleted | overwrite local, `is_dirty = false` |
| any, older | newer, deleted | hard delete local |
| equal timestamps | | local is kept; it will be pushed |

Timestamps come from device clocks, so clock skew between devices can pick the wrong winner. A server-assigned version number would remove that class of bug; it is not in this design because the contract is intentionally small.

## Failure modes

| Situation | Behaviour |
| --- | --- |
| No server configured | `SyncOutcome.disabled`, UI says sync is not set up, nothing throws |
| No network | `SyncOutcome.offline`, changes stay queued locally |
| Timeout | `SyncApiException('Sync server timed out.')`, rows stay dirty |
| 401 / 403 | `SyncApiException('Sync server rejected the API key.')` |
| 5xx | `SyncApiException('Sync server responded with HTTP 500.')` |
| Bad JSON | `SyncApiException('The sync server returned malformed JSON.')` |

There is no automatic retry with backoff. The triggers above (app start, reconnect, manual) are the retry policy, and they are enough for a practice app; a backoff timer in `SyncBloc` is the natural next step.

## What a server has to do

A minimal implementation stores notes per user and keeps a monotonic cursor per user:

1. Authenticate the bearer token, resolve the user.
2. Upsert each incoming change if its `updatedAt` is newer than the stored row's `updatedAt` (the same last-write-wins rule, applied server-side).
3. Return every note changed since the request `cursor`, including tombstones.
4. Return a new cursor and the server time.

Notes the server sees with `deletedAt` set can be hard-deleted once every device has acknowledged them; until then they are returned as tombstones.

Categories are not synced. They are local-only in this app: the ids of the three built-in categories are stable, but user-created categories stay on the device that created them. That is a deliberate scope cut, and the first thing to add if sync becomes real.

## Configuring a server

```bash
flutter run --dart-define=SYNC_BASE_URL=https://api.example.com/v1 \
            --dart-define=SYNC_API_KEY=dev-token
```

`AppConfig.fromEnvironment` reads both with `String.fromEnvironment`, so they are compile-time constants and there is no secrets file in the repo. With an empty URL, `injector.dart` registers `UnconfiguredSyncApi` instead of `DioSyncApi`.
