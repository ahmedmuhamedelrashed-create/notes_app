import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../bloc/categories_bloc.dart';
import '../bloc/categories_state.dart';
import 'category_labels.dart';
import 'manage_categories_sheet.dart';

/// "All" plus one chip per category, with a shortcut to manage them.
class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({required this.selectedId, required this.onSelected, super.key});

  final String? selectedId;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<CategoriesBloc, CategoriesState>(
      builder: (context, state) {
        return SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ChoiceChip(
                  label: Text(l10n.allNotes),
                  selected: selectedId == null,
                  onSelected: (_) => onSelected(null),
                ),
              ),
              for (final category in state.categories)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(categoryLabel(l10n, category)),
                    selected: selectedId == category.id,
                    onSelected: (_) => onSelected(category.id),
                  ),
                ),
              ActionChip(
                avatar: const Icon(Icons.tune, size: 18),
                label: Text(l10n.manageCategories),
                onPressed: () => showManageCategoriesSheet(context),
              ),
            ],
          ),
        );
      },
    );
  }
}
