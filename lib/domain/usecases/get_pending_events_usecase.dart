import 'package:injectable/injectable.dart';
import '../entities/attendance.dart';
import '../repositories/attendance_repository.dart';

@lazySingleton
class GetPendingEventsUseCase {
  final AttendanceRepository _repository;
  const GetPendingEventsUseCase(this._repository);

  Future<List<PendingEvent>> call({required int memberId}) =>
      _repository.getPendingEvents(memberId: memberId);
}
