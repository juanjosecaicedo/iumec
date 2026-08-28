import 'package:injectable/injectable.dart';
import '../entities/volunteer_enrollment_page.dart';
import '../repositories/volunteer_repository.dart';

class GetVolunteerEnrollmentsPagedParams {
  final int memberId;
  final int page;
  final int perPage;

  const GetVolunteerEnrollmentsPagedParams({
    required this.memberId,
    this.page = 1,
    this.perPage = 15,
  });
}

@lazySingleton
class GetVolunteerEnrollmentsPagedUseCase {
  final VolunteerRepository _repository;
  const GetVolunteerEnrollmentsPagedUseCase(this._repository);

  Future<VolunteerEnrollmentPage> call(
    GetVolunteerEnrollmentsPagedParams params,
  ) => _repository.getEnrollments(
    memberId: params.memberId,
    page: params.page,
    perPage: params.perPage,
  );
}
