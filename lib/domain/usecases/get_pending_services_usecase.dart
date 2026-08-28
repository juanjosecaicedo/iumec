import 'package:injectable/injectable.dart';
import '../entities/attendance.dart';
import '../repositories/attendance_repository.dart';

@lazySingleton
class GetPendingServicesUseCase {
  final AttendanceRepository _repository;
  const GetPendingServicesUseCase(this._repository);

  Future<List<PendingService>> call({required int memberId}) =>
      _repository.getPendingServices(memberId: memberId);
}
