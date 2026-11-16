import 'package:injectable/injectable.dart';
import '../../domain/entities/attendance.dart';
import '../../domain/entities/attendance_page.dart';
import '../../domain/entities/attendance_summary.dart';
import '../../domain/entities/create_attendance_params.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../sources/remote/attendance_remote_data_source.dart';

@LazySingleton(as: AttendanceRepository)
class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceRemoteDataSource _remote;
  const AttendanceRepositoryImpl(this._remote);

  @override
  Future<AttendanceSummary> getAttendanceSummary({required int memberId}) =>
      _remote.getAttendanceSummary(memberId: memberId);

  @override
  Future<List<PendingEvent>> getPendingEvents({required int memberId}) =>
      _remote.getPendingEvents(memberId: memberId);

  @override
  Future<List<PendingService>> getPendingServices({required int memberId}) =>
      _remote.getPendingServices(memberId: memberId);

  @override
  Future<AttendancePage> getAttendances({
    required int memberId,
    int page = 1,
    int perPage = 15,
  }) => _remote.getAttendances(memberId: memberId, page: page, perPage: perPage);

  @override
  Future<Attendance> getAttendanceDetail({
    required int id,
    required int memberId,
  }) => _remote.getAttendanceDetail(id: id, memberId: memberId);

  @override
  Future<Attendance> createAttendance(CreateAttendanceParams params) =>
      _remote.createAttendance(params);
}
