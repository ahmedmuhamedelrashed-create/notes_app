import '../../../../core/l10n/app_localizations.dart';
import '../../domain/entities/category.dart';

/// The category label in the active language. Built-in categories carry a
/// localization key; user-created ones only have the name they were given.
String categoryLabel(AppLocalizations l10n, Category category) {
  return switch (category.defaultKey) {
    'categoryPersonal' => l10n.categoryPersonal,
    'categoryWork' => l10n.categoryWork,
    'categoryIdeas' => l10n.categoryIdeas,
    _ => category.name,
  };
}

/// Label for a note's category id, or null when the note has none (or the
/// category was deleted).
String? categoryNameFor(AppLocalizations l10n, List<Category> categories, String? id) {
  if (id == null) return null;
  for (final category in categories) {
    if (category.id == id) return categoryLabel(l10n, category);
  }
  return null;
}
