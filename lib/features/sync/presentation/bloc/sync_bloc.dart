import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/connectivity/connectivity_service.dart';
import '../../domain/entities/sync_result.dart';
import '../../domain/repositories/sync_repository.dart';
import 'sync_event.dart';
import 'sync_state.dart';

/// Runs sync when the app opens with a network, when the connection comes
/// back, and when the user asks for it. Failures never touch local data: the
/// rows stay dirty and are retried on the next trigger.
class SyncBloc extends Bloc<SyncEvent, SyncState> {
  SyncBloc({required SyncRepository sync, required ConnectivityService connectivity})
    : _sync = sync,
      _connectivity = connectivity,
      super(const SyncState()) {
    on<SyncStarted>(_onStarted);
    on<SyncRequested>(_onRequested);
    on<SyncConnectivityChanged>(_onConnectivityChanged);
    on<SyncResultReceived>(_onResultReceived);
  }

  final SyncRepository _sync;
  final ConnectivityService _connectivity;

  StreamSubscription<bool>? _connectivitySubscription;

  Future<void> _onStarted(SyncStarted event, Emitter<SyncState> emit) async {
    _connectivitySubscription ??= _connectivity.onStatusChanged.listen((isOnline) {
      if (!isClosed) add(SyncConnectivityChanged(isOnline));
    });

    if (!_sync.isConfigured) {
      emit(state.copyWith(status: SyncStatus.disabled));
      return;
    }
    if (await _connectivity.isOnline()) add(const SyncRequested());
  }

  void _onConnectivityChanged(SyncConnectivityChanged event, Emitter<SyncState> emit) {
    if (event.isOnline && !state.isSyncing && _sync.isConfigured) {
      add(const SyncRequested());
    }
  }

  Future<void> _onRequested(SyncRequested event, Emitter<SyncState> emit) async {
    if (state.isSyncing) return;
    emit(state.copyWith(status: SyncStatus.syncing));
    final result = await _sync.syncNow();
    if (!isClosed) add(SyncResultReceived(result));
  }

  void _onResultReceived(SyncResultReceived event, Emitter<SyncState> emit) {
    final result = event.result;
    emit(
      switch (result.outcome) {
        SyncOutcome.success => state.copyWith(
          status: SyncStatus.success,
          lastSyncedAt: result.completedAt,
          pushed: result.pushed,
          pulled: result.pulled,
        ),
        SyncOutcome.offline => state.copyWith(status: SyncStatus.offline),
        SyncOutcome.disabled => state.copyWith(status: SyncStatus.disabled),
        SyncOutcome.failed => state.copyWith(
          status: SyncStatus.failure,
          message: result.message,
        ),
      },
    );
  }

  @override
  Future<void> close() async {
    await _connectivitySubscription?.cancel();
    return super.close();
  }
}
