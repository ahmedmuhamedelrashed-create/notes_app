import 'package:equatable/equatable.dart';

import '../../domain/entities/category.dart';

class CategoriesState extends Equatable {
  const CategoriesState({this.categories = const [], this.isLoaded = false});

  final List<Category> categories;
  final bool isLoaded;

  Category? byId(String? id) {
    if (id == null) return null;
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  @override
  List<Object?> get props => [categories, isLoaded];
}
