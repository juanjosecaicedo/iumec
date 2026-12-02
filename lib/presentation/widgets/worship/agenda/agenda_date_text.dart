import '../../../../core/utils/worship_date_format.dart';

/// "Dom 6 dic · 10:00 a. m." (worshipDayAndTime with a capital first letter).
String agendaDateText(String locale, DateTime date) {
  final text = worshipDayAndTime(locale, date);
  return text[0].toUpperCase() + text.substring(1);
}
