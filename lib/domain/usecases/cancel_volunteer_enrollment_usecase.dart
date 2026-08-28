import 'package:injectable/injectable.dart';
import '../entities/volunteer_enrollment.dart';
import '../repositories/volunteer_repository.dart';

@lazySingleton
class CancelVolunteerEnrollmentUseCase {
  final VolunteerRepository _repository;
  const CancelVolunteerEnrollmentUseCase(this._repository);

  Future<VolunteerEnrollment> call({required int id, required int memberId}) =>
      _repository.cancelEnrollment(id: id, memberId: memberId);
}
