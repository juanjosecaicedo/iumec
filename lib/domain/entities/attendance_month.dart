import 'attendance.dart';
import 'church_service.dart';

/// Which attendances the member's history shows.
enum AttendanceFilter { all, services, events }

/// How the history is shown on phones and tablets in portrait.
enum AttendanceView { calendar, list }

/// One month of the member's attendance, ready for the calendar: what was
/// attended each day, which days their church holds services, and how many
/// of those services have already happened and were attended.
class AttendanceMonth {
  /// The first day of the month, at midnight.
  final DateTime month;
  final Map<int, List<Attendance>> byDay;
  final Map<int, List<ChurchService>> servicesByDay;
  final int servicesHeld;
  final int servicesAttended;

  const AttendanceMonth({
    required this.month,
    required this.byDay,
    required this.servicesByDay,
    required this.servicesHeld,
    required this.servicesAttended,
  });

  int get daysInMonth => DateTime(month.year, month.month + 1, 0).day;

  /// Empty cells before day 1 in a week that starts on Monday.
  int get leadingBlanks => month.weekday - 1;

  DateTime dateOf(int day) => DateTime(month.year, month.month, day);

  static DateTime startOf(DateTime d) => DateTime(d.year, d.month);

  static AttendanceMonth build({
    required List<Attendance> attendances,
    required List<ChurchService> services,
    required DateTime month,
    required DateTime now,
  }) {
    final first = startOf(month);
    final byDay = <int, List<Attendance>>{};
    var attended = 0;
    for (final a in attendances) {
      final d = a.date.toLocal();
      if (d.year != first.year || d.month != first.month) continue;
      byDay.putIfAbsent(d.day, () => []).add(a);
      if (a.type == AttendanceTargetType.service) attended++;
    }

    final servicesByDay = <int, List<ChurchService>>{};
    var held = 0;
    final days = DateTime(first.year, first.month + 1, 0).day;
    for (var day = 1; day <= days; day++) {
      final date = DateTime(first.year, first.month, day);
      final todays = services.where((s) => s.day == date.weekday).toList()
        ..sort((a, b) => a.startTime.compareTo(b.startTime));
      if (todays.isEmpty) continue;
      servicesByDay[day] = todays;
      held += todays.where((s) => _startOn(date, s).isBefore(now)).length;
    }

    return AttendanceMonth(
      month: first,
      byDay: byDay,
      servicesByDay: servicesByDay,
      servicesHeld: held,
      servicesAttended: attended,
    );
  }

  static DateTime _startOn(DateTime date, ChurchService s) {
    final parts = s.startTime.split(':');
    final h = int.tryParse(parts.first) ?? 0;
    final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return DateTime(date.year, date.month, date.day, h, m);
  }

  /// When [s] starts on [day] of this month.
  DateTime serviceStart(int day, ChurchService s) => _startOn(dateOf(day), s);
}
