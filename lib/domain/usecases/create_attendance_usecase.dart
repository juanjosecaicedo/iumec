import 'package:injectable/injectable.dart';
import '../entities/attendance.dart';
import '../entities/create_attendance_params.dart';
import '../repositories/attendance_repository.dart';

@lazySingleton
class CreateAttendanceUseCase {
  final AttendanceRepository _repository;
  const CreateAttendanceUseCase(this._repository);

  Future<Attendance> call(CreateAttendanceParams params) =>
      _repository.createAttendance(params);
}
