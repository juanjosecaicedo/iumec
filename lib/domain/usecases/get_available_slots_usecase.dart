import 'package:injectable/injectable.dart';
import '../entities/booked_slot.dart';
import '../repositories/appointment_repository.dart';

@lazySingleton
class GetAvailableSlotsUseCase {
  final AppointmentRepository _repository;
  const GetAvailableSlotsUseCase(this._repository);

  Future<AvailableSlotsResult> call({
    required String date,
    int? assigneeId,
  }) => _repository.getAvailableSlots(date: date, assigneeId: assigneeId);
}
