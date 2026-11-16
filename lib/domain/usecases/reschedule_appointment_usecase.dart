import 'package:injectable/injectable.dart';
import '../entities/appointment.dart';
import '../repositories/appointment_repository.dart';

@lazySingleton
class RescheduleAppointmentUseCase {
  final AppointmentRepository _repository;
  const RescheduleAppointmentUseCase(this._repository);

  Future<Appointment> call({
    required int id,
    required int memberId,
    required DateTime scheduledAt,
  }) => _repository.rescheduleAppointment(
        id: id,
        memberId: memberId,
        scheduledAt: scheduledAt,
      );
}
