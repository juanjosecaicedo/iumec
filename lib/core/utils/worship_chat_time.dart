import 'package:intl/intl.dart';

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Time for the conversations list: hour today, then weekday, then date.
/// [yesterday] is the already translated word.
String worshipChatListTime(
  DateTime value,
  DateTime now,
  String locale, {
  required String yesterday,
}) {
  if (isSameDay(value, now)) {
    return DateFormat.jm(locale).format(value);
  }
  if (isSameDay(value, now.subtract(const Duration(days: 1)))) {
    return yesterday;
  }
  if (now.difference(value).inDays < 7) {
    return DateFormat.E(locale).format(value);
  }
  return DateFormat('d MMM', locale).format(value).replaceAll('.', '');
}

/// Day separator inside a conversation: "Hoy", "Ayer" or "dom 6 dic".
String worshipChatDayLabel(
  DateTime value,
  DateTime now,
  String locale, {
  required String today,
  required String yesterday,
}) {
  if (isSameDay(value, now)) return today;
  if (isSameDay(value, now.subtract(const Duration(days: 1)))) return yesterday;
  return DateFormat('EEE d MMM', locale).format(value).replaceAll('.', '');
}

String worshipChatHour(DateTime value, String locale) =>
    DateFormat.jm(locale).format(value);

/// "Dom 6 dic" for the line under a service chat's title.
String worshipChatMetaDay(DateTime value, String locale) {
  final text = DateFormat(
    'EEE d MMM',
    locale,
  ).format(value).replaceAll('.', '');
  return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}
