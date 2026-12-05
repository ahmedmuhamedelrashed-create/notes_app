import 'package:flutter/material.dart';

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

/// Hand-written localization instead of generated ARB files: the app needs two
/// languages and a runtime switch, and a plain class with getters keeps the
/// call sites typed (`l10n.notesTitle`) and the build simple.
abstract class AppLocalizations {
  static const supportedLocales = [Locale('en'), Locale('ar')];

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    final localizations = Localizations.of<AppLocalizations>(context, AppLocalizations);
    assert(localizations != null, 'AppLocalizations.delegate is missing from the widget tree.');
    return localizations!;
  }

  static AppLocalizations forLanguage(String languageCode) {
    return languageCode == 'ar' ? AppLocalizationsAr() : AppLocalizationsEn();
  }

  String get languageCode;

  String get appTitle;
  String get newNote;
  String get searchHint;
  String get allNotes;
  String get categories;
  String get manageCategories;
  String get addCategory;
  String get categoryName;
  String get categoryNameHint;
  String get deleteCategory;
  String get deleteCategoryBody;
  String get noCategory;
  String get uncategorized;
  String get categoryPersonal;
  String get categoryWork;
  String get categoryIdeas;

  String get save;
  String get cancel;
  String get delete;
  String get close;
  String get pin;
  String get unpin;
  String get lock;
  String get unlock;
  String get locked;
  String get removeLock;
  String get deleteNoteTitle;
  String get deleteNoteBody;
  String get noteDeleted;
  String get undo;

  String get emptyNotesTitle;
  String get emptyNotesBody;
  String get noResultsTitle;
  String get noResultsBody;
  String get titleHint;
  String get bodyHint;
  String get untitledNote;
  String noteCount(int count);

  String get settings;
  String get appearance;
  String get themeSystem;
  String get themeLight;
  String get themeDark;
  String get language;
  String get english;
  String get arabic;
  String get security;
  String get setPin;
  String get changePin;
  String get removePin;
  String get pinTitle;
  String get pinCreateTitle;
  String get pinCreateBody;
  String get pinConfirmTitle;
  String get pinMismatch;
  String get pinWrong;
  String get pinInvalid;
  String get pinSaved;
  String get pinRemoved;
  String get lockedNoteTitle;
  String get lockedNoteBody;
  String get unlockNote;

  String get sync;
  String get syncNow;
  String get syncNotConfigured;
  String get syncOffline;
  String get syncInProgress;
  String get syncSucceeded;
  String get syncFailed;
  String get syncNever;
  String get lastSync;
  String get retry;
  String get errorGeneric;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'en' || locale.languageCode == 'ar';

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations.forLanguage(locale.languageCode);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
