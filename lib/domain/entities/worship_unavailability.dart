/// A range of dates on which the member cannot serve.
class WorshipUnavailability {
  final int id;
  final DateTime startsAt;
  final DateTime endsAt;
  final String? reason;

  const WorshipUnavailability({
    required this.id,
    required this.startsAt,
    required this.endsAt,
    this.reason,
  });

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Number of calendar days covered, both ends included.
  int get days => _day(endsAt).difference(_day(startsAt)).inDays + 1;

  bool coversDay(DateTime day) {
    final d = _day(day);
    return !d.isBefore(_day(startsAt)) && !d.isAfter(_day(endsAt));
  }
}
