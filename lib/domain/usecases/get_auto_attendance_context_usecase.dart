import 'package:injectable/injectable.dart';
import '../entities/auto_attendance_context.dart';
import '../repositories/attendance_repository.dart';

@lazySingleton
class GetAutoAttendanceContextUseCase {
  final AttendanceRepository _repository;
  const GetAutoAttendanceContextUseCase(this._repository);

  Future<AutoAttendanceContext> call({required int memberId}) =>
      _repository.getAutoAttendanceContext(memberId: memberId);
}
