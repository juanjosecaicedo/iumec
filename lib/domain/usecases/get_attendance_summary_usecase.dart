import 'package:injectable/injectable.dart';
import '../entities/attendance_summary.dart';
import '../repositories/attendance_repository.dart';

@lazySingleton
class GetAttendanceSummaryUseCase {
  final AttendanceRepository _repository;
  const GetAttendanceSummaryUseCase(this._repository);

  Future<AttendanceSummary> call({required int memberId}) =>
      _repository.getAttendanceSummary(memberId: memberId);
}
