# Data flow per feature

Each section follows one user action from the widget down to SQLite and back. File paths are relative to `lib/`.

## The list: open, search, filter

```
NotesPage (features/notes/presentation/pages/notes_page.dart)
  → NotesBloc.add(NotesSubscriptionRequested)
    → NotesRepository.watchNotes(query, categoryId)          domain interface
      → NotesRepositoryImpl                                   data/repositories
        → NotesLocalDataSource.watchNotes
          → NotesDao.watchVisibleNotes                        SELECT … WHERE deleted_at IS NULL
            → drift query stream
  ← List<NoteRow> → List<Note> (mappers) → Stream<List<Note>>
  ← NotesBloc receives the stream, adds NotesStreamUpdated (internal event)
  ← NotesState(status: ready, notes: […])
  ← BlocBuilder rebuilds the ListView of NoteCard
```

Typing in the search field:

```
NotesSearchField.onChanged → NotesBloc.add(NotesSearchChanged(text))
  → state.query updated immediately (the field already shows the text)
  → 250 ms debounce timer
  → NotesSubscriptionRequested → the query above runs again with the new text
```

Selecting a category chip:

```
CategoryFilterBar.onSelected(id) → NotesBloc.add(NotesCategoryFilterChanged(id))
  → state.categoryId updated → query re-subscribed immediately
```

The database stream is the only source of list updates. Pinning, editing and deleting do not patch the list in memory; they write, and the stream re-emits.

## Create a note

```
FAB → context.push('/note/new')
  → NoteEditorPage(noteId: null)
    → NoteEditorBloc.add(NoteEditorStarted(null))
      → SettingsRepository.read()                     (does a PIN exist?)
      → state: ready, isNew: true, note = Note(uuid, '', '')
      (nothing is written yet)
User types → NoteEditorTitleChanged / NoteEditorBodyChanged
  → state updated, 400 ms debounce timer
  → timer fires → saveNow() → NoteEditorSaveRequested
    → NotesRepository.save(note.copyWith(updatedAt: now, isDirty: true))
      → NotesLocalDataSource.saveLocal → NotesDao.saveLocal → INSERT … ON CONFLICT DO UPDATE
Back → PopScope intercepts, awaits saveNow(), then pops
```

An untouched blank note is never written: `saveNow` returns early when the note is new and both title and body are empty.

## Edit a note

```
NoteCard.onTap → context.push('/note/<id>')
  → NoteEditorBloc.add(NoteEditorStarted(id))
    → NotesRepository.findById(id) → SELECT by primary key
    → state: ready, isNew: false, isRevealed: !note.isLocked
  → _NoteEditorView fills the two TextEditingControllers once
Typing → same debounce → saveNow → save() → updated_at bumped, is_dirty = true
```

The controllers are filled once, on the first ready state, so a rebuild never resets the cursor. A locked note is not filled until it is revealed.

## Delete a note

```
NoteCard menu → confirm dialog → NotesBloc.add(NoteDeleted(id))
  → NotesRepository.delete(id)
    → NotesDao.softDelete: deleted_at = now, updated_at = now, is_dirty = 1, is_pinned = 0
  → the list query (WHERE deleted_at IS NULL) re-emits without the note
```

From the editor: `NoteEditorBloc.add(NoteEditorDeleted)` → same repository call, then the page pops. A new, never-saved note just pops.

The row is not gone: it is a tombstone waiting for the sync layer (`docs/sync.md`).

## Pin a note

```
NoteCard menu → NotesBloc.add(NotePinned(id, isPinned: true))
  → NotesRepository.setPinned → NotesDao.setPinned: is_pinned = 1, updated_at = now, is_dirty = 1
  → the list query re-emits, ORDER BY is_pinned DESC, updated_at DESC puts it on top
```

## Lock and unlock a note

Two pieces of state:

- `notes.is_locked` — persisted and synced. The note needs the PIN to be shown.
- `NoteEditorState.isRevealed` — session state. Opening a locked note starts with `isRevealed: false`.

Locking:

```
Editor lock icon (note.isLocked == false)
  → PinFlows.ensurePin(context, l10n)          core/lock/pin_flows.dart
      no PIN yet → create dialog (4-6 digits, entered twice)
      → SettingsRepository.setPin(pin)         salt + SHA-256 → app_settings.pin_hash / pin_salt
  → NoteEditorBloc.add(NoteEditorLockEnabled)
    → note.copyWith(isLocked: true) → NotesRepository.save → UPDATE … is_locked = 1
    → isRevealed stays true: the user just locked it
```

Opening a locked note:

```
NoteEditorStarted(id) → state.isRevealed = false → _LockedNoteView
"Unlock note" → PIN dialog → NoteEditorBloc.add(NoteEditorUnlockRequested(pin))
  → SettingsRepository.verifyPin(pin)            hash(pin, salt) == pin_hash
  → ok: isRevealed = true, controllers filled
  → wrong: state.pinRejected = true → snackbar, still hidden
```

Removing the lock requires the PIN (`NoteEditorLockDisabled(pin)`); the note is unlocked and saved with `is_locked = 0`.

The list never reveals content: `NoteCard` shows a lock icon and the "Locked" label instead of the body, regardless of what any editor did.

## Categories

```
Manage sheet (CategoryFilterBar → showManageCategoriesSheet)
  → CategoriesBloc.add(CategoryCreated(name))
    → CategoriesRepository.create(name)
      → uuid → CategoriesLocalDataSource.create → CategoriesDao.upsert → INSERT
  → categories stream re-emits → CategoriesState
  → filter bar, editor chips and note cards re-render with the new chip

Delete: CategoriesBloc.add(CategoryDeleted(id)) → CategoriesDao.deleteById
  → notes.category_id is set to NULL by the ON DELETE SET NULL foreign key
  → those notes show as uncategorized
```

`categoryLabel(l10n, category)` in `features/categories/presentation/widgets/category_labels.dart` resolves built-in categories through their localization key and falls back to the stored name.

## Settings: theme, language, PIN

```
SettingsPage → SettingsBloc.add(SettingsThemeModeChanged(mode))
  → SettingsRepository.setThemeMode → SettingsDao.patch → UPDATE app_settings
  → settings stream re-emits → SettingsState → NotesApp rebuilds MaterialApp.router
     with the new themeMode (the whole app changes, no restart)

Language: same path with SettingsLanguageChanged('ar')
  → MaterialApp.router locale = Locale('ar')
  → AppLocalizations.delegate loads AppLocalizationsAr
  → text direction flips to RTL for the entire tree

PIN: PinFlows.createPin / verifyPin → SettingsRepository → app_settings.pin_hash, pin_salt
  hasPin reaches the UI through SettingsState (the hash never leaves the data layer)
```

## Sync

```
App start        → SyncBloc.add(SyncStarted) → subscribes to ConnectivityService
                 → if configured and online → SyncRequested
Network returns  → SyncEvent → SyncRequested
Manual           → cloud icon / pull to refresh / "Sync now" → SyncRequested

SyncRequested → SyncService.syncNow()
  1. dirty rows   ← NotesLocalDataSource.dirtyNotes ← SELECT … WHERE is_dirty = 1
  2. cursor       ← SettingsRepository.readSyncState
  3. POST /sync   ← SyncApi (DioSyncApi or a fake in tests)
  4. push side    → NotesDao.markSynced, NotesDao.purgeDeleted
  5. pull side    → per remote note: NotesDao.findById → compare updated_at
                    → NotesDao.upsert (is_dirty = 0) or hardDelete
  6. cursor       → SettingsRepository.writeSyncState
  → SyncResult(outcome, pushed, pulled)
  → SyncBloc emits SyncState → SyncIndicator and the settings tile
```

Because steps 4 and 5 write to the same tables the screens are watching, the list updates on its own when a pull brings new notes in.
