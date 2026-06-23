import '../entities/appointment.dart';
import '../repositories/appointment_repository.dart';

class GetAppointmentCategoriesUseCase {
  final AppointmentRepository _repository;
  const GetAppointmentCategoriesUseCase(this._repository);

  Future<List<AppointmentCategory>> call() =>
      _repository.getAvailableCategories();
}
