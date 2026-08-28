import 'package:injectable/injectable.dart';
import '../entities/appointment.dart';
import '../repositories/appointment_repository.dart';

@lazySingleton
class GetAppointmentDetailUseCase {
  final AppointmentRepository _repository;
  const GetAppointmentDetailUseCase(this._repository);

  Future<Appointment> call({required int id, required int memberId}) =>
      _repository.getAppointmentDetail(id: id, memberId: memberId);
}
