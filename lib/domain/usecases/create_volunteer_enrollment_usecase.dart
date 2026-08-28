import 'package:injectable/injectable.dart';
import '../entities/create_volunteer_enrollment_params.dart';
import '../entities/volunteer_enrollment.dart';
import '../repositories/volunteer_repository.dart';

@lazySingleton
class CreateVolunteerEnrollmentUseCase {
  final VolunteerRepository _repository;
  const CreateVolunteerEnrollmentUseCase(this._repository);

  Future<VolunteerEnrollment> call(CreateVolunteerEnrollmentParams params) =>
      _repository.createEnrollment(params);
}
