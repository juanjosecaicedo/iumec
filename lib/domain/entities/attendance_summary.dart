class AttendanceSummary {
  final int memberId;
  final int totalAttendances;
  final int totalEvents;
  final int totalServices;
  final DateTime? lastAttendanceDate;
  final int streakWeeks;

  const AttendanceSummary({
    required this.memberId,
    required this.totalAttendances,
    required this.totalEvents,
    required this.totalServices,
    this.lastAttendanceDate,
    required this.streakWeeks,
  });
}
