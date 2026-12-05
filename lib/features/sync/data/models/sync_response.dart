import 'note_payload.dart';

class SyncResponse {
  const SyncResponse({required this.serverTime, required this.changes, this.cursor});

  factory SyncResponse.fromJson(Map<String, dynamic> json) {
    final rawChanges = json['changes'] as List<dynamic>? ?? const [];
    return SyncResponse(
      cursor: json['cursor'] as String?,
      serverTime: DateTime.parse(json['serverTime'] as String).toUtc(),
      changes: rawChanges
          .map((change) => NotePayload.fromJson(change as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Opaque token to send back on the next call. Null means "start from now".
  final String? cursor;

  /// The server's clock at the time it answered; used to stamp what it stored.
  final DateTime serverTime;

  /// Notes changed on the server since the request cursor, including tombstones.
  final List<NotePayload> changes;
}
