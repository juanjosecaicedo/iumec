import '../entities/attendance.dart';
import '../entities/attendance_page.dart';
import '../entities/attendance_summary.dart';
import '../entities/create_attendance_params.dart';

abstract class AttendanceRepository {
  Future<AttendanceSummary> getAttendanceSummary({required int memberId});
  Future<List<PendingEvent>> getPendingEvents({required int memberId});
  Future<List<PendingService>> getPendingServices({required int memberId});
  Future<AttendancePage> getAttendances({
    required int memberId,
    int page = 1,
    int perPage = 15,
  });
  Future<Attendance> getAttendanceDetail({
    required int id,
    required int memberId,
  });
  Future<Attendance> createAttendance(CreateAttendanceParams params);
}
