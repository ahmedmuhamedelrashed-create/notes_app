import 'package:equatable/equatable.dart';

enum SyncOutcome {
  /// The round trip completed; [SyncResult.pushed] and [SyncResult.pulled]
  /// say how much moved.
  success,

  /// No `SYNC_BASE_URL` was supplied at build time.
  disabled,

  /// No network, so nothing was attempted.
  offline,

  /// The request failed; local data is untouched and still queued.
  failed,
}

class SyncResult extends Equatable {
  const SyncResult({
    required this.outcome,
    this.pushed = 0,
    this.pulled = 0,
    this.message,
    this.completedAt,
  });

  final SyncOutcome outcome;
  final int pushed;
  final int pulled;
  final String? message;
  final DateTime? completedAt;

  bool get isSuccess => outcome == SyncOutcome.success;

  @override
  List<Object?> get props => [outcome, pushed, pulled, message, completedAt];
}
