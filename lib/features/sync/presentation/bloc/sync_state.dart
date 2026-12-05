import 'package:equatable/equatable.dart';


enum SyncStatus { idle, syncing, success, failure, disabled, offline }

class SyncState extends Equatable {
  const SyncState({
    this.status = SyncStatus.idle,
    this.message,
    this.lastSyncedAt,
    this.pushed = 0,
    this.pulled = 0,
  });

  final SyncStatus status;
  final String? message;
  final DateTime? lastSyncedAt;
  final int pushed;
  final int pulled;

  bool get isSyncing => status == SyncStatus.syncing;

  SyncState copyWith({
    SyncStatus? status,
    String? message,
    DateTime? lastSyncedAt,
    int? pushed,
    int? pulled,
  }) {
    return SyncState(
      status: status ?? this.status,
      message: message,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      pushed: pushed ?? this.pushed,
      pulled: pulled ?? this.pulled,
    );
  }

  @override
  List<Object?> get props => [status, message, lastSyncedAt, pushed, pulled];
}
