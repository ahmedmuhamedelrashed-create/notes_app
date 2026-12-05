import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/category.dart';
import '../../domain/repositories/categories_repository.dart';
import 'categories_event.dart';
import 'categories_state.dart';

class CategoriesBloc extends Bloc<CategoriesEvent, CategoriesState> {
  CategoriesBloc({required CategoriesRepository repository})
    : _repository = repository,
      super(const CategoriesState()) {
    on<CategoriesSubscriptionRequested>(_onSubscriptionRequested);
    on<CategoryCreated>(_onCreated);
    on<CategoryDeleted>(_onDeleted);
    on<CategoriesUpdated>(_onUpdated);
  }

  final CategoriesRepository _repository;
  StreamSubscription<List<Category>>? _subscription;

  void _onSubscriptionRequested(
    CategoriesSubscriptionRequested event,
    Emitter<CategoriesState> emit,
  ) {
    _subscription?.cancel();
    _subscription = _repository.watchAll().listen(
      (categories) {
        if (!isClosed) add(CategoriesUpdated(categories));
      },
    );
  }

  Future<void> _onCreated(CategoryCreated event, Emitter<CategoriesState> emit) async {
    final name = event.name.trim();
    if (name.isEmpty) return;
    await _repository.create(name);
  }

  Future<void> _onDeleted(CategoryDeleted event, Emitter<CategoriesState> emit) async {
    await _repository.delete(event.id);
  }

  void _onUpdated(CategoriesUpdated event, Emitter<CategoriesState> emit) {
    emit(CategoriesState(categories: event.categories, isLoaded: true));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
