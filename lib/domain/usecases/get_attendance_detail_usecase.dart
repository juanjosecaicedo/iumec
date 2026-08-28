import 'package:injectable/injectable.dart';
import '../entities/attendance.dart';
import '../repositories/attendance_repository.dart';

@lazySingleton
class GetAttendanceDetailUseCase {
  final AttendanceRepository _repository;
  const GetAttendanceDetailUseCase(this._repository);

  Future<Attendance> call({required int id, required int memberId}) =>
      _repository.getAttendanceDetail(id: id, memberId: memberId);
}
