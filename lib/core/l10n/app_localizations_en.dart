import 'app_localizations.dart';

class AppLocalizationsEn extends AppLocalizations {
  @override
  String get languageCode => 'en';

  @override
  String get appTitle => 'Notes';
  @override
  String get newNote => 'New note';
  @override
  String get searchHint => 'Search notes';
  @override
  String get allNotes => 'All';
  @override
  String get categories => 'Categories';
  @override
  String get manageCategories => 'Manage categories';
  @override
  String get addCategory => 'Add category';
  @override
  String get categoryName => 'Category name';
  @override
  String get categoryNameHint => 'e.g. Recipes';
  @override
  String get deleteCategory => 'Delete category';
  @override
  String get deleteCategoryBody => 'Its notes stay, and become uncategorized.';
  @override
  String get noCategory => 'No category';
  @override
  String get uncategorized => 'Uncategorized';
  @override
  String get categoryPersonal => 'Personal';
  @override
  String get categoryWork => 'Work';
  @override
  String get categoryIdeas => 'Ideas';

  @override
  String get save => 'Save';
  @override
  String get cancel => 'Cancel';
  @override
  String get delete => 'Delete';
  @override
  String get close => 'Close';
  @override
  String get pin => 'Pin';
  @override
  String get unpin => 'Unpin';
  @override
  String get lock => 'Lock';
  @override
  String get unlock => 'Unlock';
  @override
  String get locked => 'Locked';
  @override
  String get removeLock => 'Remove lock';
  @override
  String get deleteNoteTitle => 'Delete note?';
  @override
  String get deleteNoteBody => 'It will be deleted on every device it syncs with.';
  @override
  String get noteDeleted => 'Note deleted';
  @override
  String get undo => 'Undo';

  @override
  String get emptyNotesTitle => 'No notes yet';
  @override
  String get emptyNotesBody => 'Tap + to write your first note.';
  @override
  String get noResultsTitle => 'Nothing found';
  @override
  String get noResultsBody => 'Try another word or category.';
  @override
  String get titleHint => 'Title';
  @override
  String get bodyHint => 'Start writing...';
  @override
  String get untitledNote => 'Untitled';
  @override
  String noteCount(int count) => count == 1 ? '1 note' : '$count notes';

  @override
  String get settings => 'Settings';
  @override
  String get appearance => 'Appearance';
  @override
  String get themeSystem => 'System';
  @override
  String get themeLight => 'Light';
  @override
  String get themeDark => 'Dark';
  @override
  String get language => 'Language';
  @override
  String get english => 'English';
  @override
  String get arabic => 'Arabic';
  @override
  String get security => 'Security';
  @override
  String get setPin => 'Set a PIN';
  @override
  String get changePin => 'Change PIN';
  @override
  String get removePin => 'Remove PIN';
  @override
  String get pinTitle => 'Enter PIN';
  @override
  String get pinCreateTitle => 'Create a PIN';
  @override
  String get pinCreateBody => 'Used to open locked notes. 4 to 6 digits.';
  @override
  String get pinConfirmTitle => 'Confirm PIN';
  @override
  String get pinMismatch => 'The PINs do not match';
  @override
  String get pinWrong => 'Wrong PIN';
  @override
  String get pinInvalid => 'Use 4 to 6 digits';
  @override
  String get pinSaved => 'PIN saved';
  @override
  String get pinRemoved => 'PIN removed';
  @override
  String get lockedNoteTitle => 'This note is locked';
  @override
  String get lockedNoteBody => 'Enter your PIN to read and edit it.';
  @override
  String get unlockNote => 'Unlock note';

  @override
  String get sync => 'Sync';
  @override
  String get syncNow => 'Sync now';
  @override
  String get syncNotConfigured => 'No sync server configured. Notes stay on this device.';
  @override
  String get syncOffline => 'Offline. Changes are saved on this device.';
  @override
  String get syncInProgress => 'Syncing...';
  @override
  String get syncSucceeded => 'Synced';
  @override
  String get syncFailed => 'Sync failed';
  @override
  String get syncNever => 'Not synced yet';
  @override
  String get lastSync => 'Last sync';
  @override
  String get retry => 'Retry';
  @override
  String get errorGeneric => 'Something went wrong';
}
