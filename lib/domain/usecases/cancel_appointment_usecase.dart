import 'package:injectable/injectable.dart';
import '../entities/appointment.dart';
import '../repositories/appointment_repository.dart';

@lazySingleton
class CancelAppointmentUseCase {
  final AppointmentRepository _repository;
  const CancelAppointmentUseCase(this._repository);

  Future<Appointment> call({required int id, required int memberId}) =>
      _repository.cancelAppointment(id: id, memberId: memberId);
}
