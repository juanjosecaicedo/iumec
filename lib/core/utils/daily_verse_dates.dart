import 'package:intl/intl.dart';

/// Dates of a daily verse assignment as the member reads them.
abstract final class DailyVerseDates {
  static String _locale(bool english) => english ? 'en' : 'es_CO';

  static DateTime? parse(String? iso) {
    if (iso == null || iso.isEmpty) return null;
    return DateTime.tryParse(iso)?.toLocal();
  }

  /// "vie 18 dic, 6:00 PM".
  static String deadline(String? iso, {bool english = false}) {
    final value = parse(iso);
    if (value == null) return '';
    final day = DateFormat('EEE d MMM', _locale(english)).format(value).replaceAll('.', '');
    return '$day, ${DateFormat('h:mm a', 'en').format(value)}';
  }

  /// "sáb 19 dic".
  static String day(String? isoDate, {bool english = false}) {
    final value = parse(isoDate);
    if (value == null) return isoDate ?? '';
    return DateFormat('EEE d MMM', _locale(english)).format(value).replaceAll('.', '');
  }

  /// "sábado".
  static String weekday(String? isoDate, {bool english = false}) {
    final value = parse(isoDate);
    if (value == null) return '';
    return DateFormat('EEEE', _locale(english)).format(value);
  }

  /// "5:00 AM" from the configured 'HH:mm'.
  static String time(String? hhmm) {
    final parts = (hhmm ?? '').split(':');
    final h = int.tryParse(parts.first);
    if (h == null) return '';
    final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return DateFormat('h:mm a', 'en').format(DateTime(2000, 1, 1, h, m));
  }

  /// "DIC" and "19" for the date tile.
  static (String, String) tile(String? isoDate, {bool english = false}) {
    final value = parse(isoDate);
    if (value == null) return ('', '');
    final month = DateFormat('MMM', _locale(english)).format(value).replaceAll('.', '').toUpperCase();
    return (month, '${value.day}');
  }

  /// Days and hours left until [iso], or null when it already passed.
  static (int, int)? remaining(String? iso, {DateTime? now}) {
    final value = parse(iso);
    if (value == null) return null;
    final left = value.difference(now ?? DateTime.now());
    if (left.isNegative) return null;
    return (left.inDays, left.inHours % 24);
  }
}
