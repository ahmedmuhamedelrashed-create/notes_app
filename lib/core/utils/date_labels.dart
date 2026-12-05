import 'package:intl/intl.dart';

/// Short timestamp for note cards: time today, weekday this week, date after.
String formatNoteTimestamp(DateTime date, String languageCode) {
  final local = date.toLocal();
  final now = DateTime.now();
  final isToday =
      local.year == now.year && local.month == now.month && local.day == now.day;
  if (isToday) return DateFormat.jm(languageCode).format(local);

  final difference = now.difference(local).inDays;
  if (difference < 7) return DateFormat.E(languageCode).format(local);

  return DateFormat.yMMMd(languageCode).format(local);
}

String formatDateTime(DateTime date, String languageCode) {
  return DateFormat.yMMMd(languageCode).add_jm().format(date.toLocal());
}
