import 'package:injectable/injectable.dart';
import '../entities/appointment.dart';
import '../entities/create_appointment_params.dart';
import '../repositories/appointment_repository.dart';

@lazySingleton
class CreateAppointmentUseCase {
  final AppointmentRepository _repository;
  const CreateAppointmentUseCase(this._repository);

  Future<Appointment> call(CreateAppointmentParams params) =>
      _repository.createAppointment(params);
}
