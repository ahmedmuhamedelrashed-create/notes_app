import 'note_payload.dart';

/// One round trip carries both directions: what this device changed, and
/// everything the server has since [cursor].
class SyncRequest {
  const SyncRequest({this.cursor, this.changes = const []});

  final String? cursor;
  final List<NotePayload> changes;

  Map<String, dynamic> toJson() {
    return {
      'cursor': cursor,
      'changes': changes.map((change) => change.toJson()).toList(),
    };
  }
}
