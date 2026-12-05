import 'package:equatable/equatable.dart';

import '../../domain/entities/sync_result.dart';

sealed class SyncEvent extends Equatable {
  const SyncEvent();

  @override
  List<Object?> get props => [];
}

/// Starts listening to connectivity and syncs once if there is a network.
final class SyncStarted extends SyncEvent {
  const SyncStarted();
}

/// Manual trigger: pull to refresh, the settings button, or a regained
/// connection.
final class SyncRequested extends SyncEvent {
  const SyncRequested();
}

final class SyncConnectivityChanged extends SyncEvent {
  const SyncConnectivityChanged(this.isOnline);

  final bool isOnline;

  @override
  List<Object?> get props => [isOnline];
}

final class SyncResultReceived extends SyncEvent {
  const SyncResultReceived(this.result);

  final SyncResult result;

  @override
  List<Object?> get props => [result];
}
