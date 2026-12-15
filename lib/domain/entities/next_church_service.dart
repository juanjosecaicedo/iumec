import 'church_service.dart';

/// The next time a church holds one of its weekly services.
class NextChurchService {
  final ChurchService service;
  final DateTime startsAt;

  /// 0 = today, 1 = tomorrow, up to 7 (same weekday next week).
  final int daysAhead;

  const NextChurchService({
    required this.service,
    required this.startsAt,
    required this.daysAhead,
  });

  bool get isToday => daysAhead == 0;
  bool get isTomorrow => daysAhead == 1;

  /// Finds the first service that starts after [now], looking up to one week
  /// ahead. Returns null when there are no services.
  static NextChurchService? find(List<ChurchService> services, DateTime now) {
    NextChurchService? best;
    for (final s in services) {
      final parts = s.startTime.split(':');
      final hour = int.tryParse(parts.first) ?? 0;
      final minute = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
      var days = (s.day - now.weekday) % 7;
      var at = DateTime(now.year, now.month, now.day + days, hour, minute);
      if (!at.isAfter(now)) {
        days += 7;
        at = DateTime(now.year, now.month, now.day + days, hour, minute);
      }
      if (best == null || at.isBefore(best.startsAt)) {
        best = NextChurchService(service: s, startsAt: at, daysAhead: days);
      }
    }
    return best;
  }
}
