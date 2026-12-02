import 'package:intl/intl.dart';

/// The API sends dates without a zone, already in the church's time
/// (`2026-12-06 10:00:00`), so they are read as local times, never converted.
DateTime parseWorshipDateTime(String value) =>
    DateTime.parse(value.contains('T') ? value : value.replaceFirst(' ', 'T'));

/// The way the API expects a local date and time back.
String toWorshipApiDateTime(DateTime value) =>
    DateFormat('yyyy-MM-dd HH:mm:ss').format(value);

String toWorshipApiDate(DateTime value) =>
    DateFormat('yyyy-MM-dd').format(value);

String worshipMonthShort(String locale, DateTime value) =>
    DateFormat.MMM(locale).format(value).replaceAll('.', '');

/// "dom 6 dic · 10:00 a. m."
String worshipDayAndTime(String locale, DateTime value) =>
    '${DateFormat('EEE d MMM', locale).format(value).replaceAll('.', '')}'
    ' · ${DateFormat.jm(locale).format(value)}';
