import 'package:injectable/injectable.dart';
import '../entities/appointment_page.dart';
import '../repositories/appointment_repository.dart';

class GetAppointmentsPagedParams {
  final int memberId;
  final int page;
  final int perPage;

  const GetAppointmentsPagedParams({
    required this.memberId,
    this.page = 1,
    this.perPage = 15,
  });
}

@lazySingleton
class GetAppointmentsPagedUseCase {
  final AppointmentRepository _repository;
  const GetAppointmentsPagedUseCase(this._repository);

  Future<AppointmentPage> call(GetAppointmentsPagedParams params) =>
      _repository.getAppointments(
        memberId: params.memberId,
        page: params.page,
        perPage: params.perPage,
      );
}
