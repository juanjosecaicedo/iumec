/// Birthday dates as the API sends them ("1990-12-15", with or without time).

/// True when [birthDate] falls on the same month and day as [day]. Someone
/// born on 29 February celebrates on the 28th in years without a 29th.
bool isBirthdayOn(String? birthDate, DateTime day) {
  final d = DateTime.tryParse(birthDate?.trim() ?? '');
  if (d == null) return false;
  return isSameBirthday(d.month, d.day, day);
}

bool isSameBirthday(int month, int dayOfMonth, DateTime day) {
  if (month == 2 && dayOfMonth == 29 && !_isLeap(day.year)) {
    return day.month == 2 && day.day == 28;
  }
  return day.month == month && day.day == dayOfMonth;
}

/// The next date (today included) of a birthday on [month]/[dayOfMonth].
DateTime nextBirthday(int month, int dayOfMonth, DateTime today) {
  final start = DateTime(today.year, today.month, today.day);
  for (var y = start.year; y <= start.year + 1; y++) {
    final dd = month == 2 && dayOfMonth == 29 && !_isLeap(y) ? 28 : dayOfMonth;
    final date = DateTime(y, month, dd);
    if (!date.isBefore(start)) return date;
  }
  return DateTime(start.year + 1, month, dayOfMonth);
}

/// "2026-12-15", used to remember things once per day.
String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

bool _isLeap(int y) => (y % 4 == 0 && y % 100 != 0) || y % 400 == 0;
