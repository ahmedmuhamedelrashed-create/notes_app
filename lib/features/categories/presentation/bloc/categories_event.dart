import 'package:equatable/equatable.dart';

import '../../domain/entities/category.dart';

sealed class CategoriesEvent extends Equatable {
  const CategoriesEvent();

  @override
  List<Object?> get props => [];
}

final class CategoriesSubscriptionRequested extends CategoriesEvent {
  const CategoriesSubscriptionRequested();
}

final class CategoryCreated extends CategoriesEvent {
  const CategoryCreated(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

final class CategoryDeleted extends CategoriesEvent {
  const CategoryDeleted(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

final class CategoriesUpdated extends CategoriesEvent {
  const CategoriesUpdated(this.categories);

  final List<Category> categories;

  @override
  List<Object?> get props => [categories];
}
