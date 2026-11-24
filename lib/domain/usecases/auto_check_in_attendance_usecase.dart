import 'package:injectable/injectable.dart';
import '../entities/auto_attendance_context.dart';
import '../repositories/attendance_repository.dart';

@lazySingleton
class AutoCheckInAttendanceUseCase {
  final AttendanceRepository _repository;
  const AutoCheckInAttendanceUseCase(this._repository);

  Future<AutoAttendanceCheckInResult> call({
    required int memberId,
    required double latitude,
    required double longitude,
    int? serviceId,
    int? eventId,
  }) => _repository.autoCheckIn(
    memberId: memberId,
    latitude: latitude,
    longitude: longitude,
    serviceId: serviceId,
    eventId: eventId,
  );
}
