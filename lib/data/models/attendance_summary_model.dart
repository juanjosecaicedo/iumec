import '../../domain/entities/attendance_summary.dart';

class AttendanceSummaryModel extends AttendanceSummary {
  const AttendanceSummaryModel({
    required super.memberId,
    required super.totalAttendances,
    required super.totalEvents,
    required super.totalServices,
    super.lastAttendanceDate,
    required super.streakWeeks,
  });

  factory AttendanceSummaryModel.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? json;
    final rawDate = data['last_attendance_date'] as String?;
    return AttendanceSummaryModel(
      memberId: (data['member_id'] as num?)?.toInt() ?? 0,
      totalAttendances: (data['total_attendances'] as num?)?.toInt() ?? 0,
      totalEvents: (data['total_events'] as num?)?.toInt() ?? 0,
      totalServices: (data['total_services'] as num?)?.toInt() ?? 0,
      lastAttendanceDate: rawDate != null ? DateTime.tryParse(rawDate) : null,
      streakWeeks: (data['streak_weeks'] as num?)?.toInt() ?? 0,
    );
  }
}
