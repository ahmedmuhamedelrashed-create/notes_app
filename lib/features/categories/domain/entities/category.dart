import 'package:equatable/equatable.dart';

/// A note grouping. [defaultKey] is set on the categories that ship with the
/// app so their label follows the active language; user-created categories
/// only have a [name].
class Category extends Equatable {
  const Category({required this.id, required this.name, this.defaultKey});

  final String id;
  final String name;
  final String? defaultKey;

  bool get isBuiltIn => defaultKey != null;

  @override
  List<Object?> get props => [id, name, defaultKey];
}
