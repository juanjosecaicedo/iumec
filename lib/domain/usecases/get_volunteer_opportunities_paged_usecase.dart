import 'package:injectable/injectable.dart';
import '../entities/volunteer_opportunity_page.dart';
import '../repositories/volunteer_repository.dart';

class GetVolunteerOpportunitiesPagedParams {
  final int memberId;
  final int page;
  final int perPage;

  const GetVolunteerOpportunitiesPagedParams({
    required this.memberId,
    this.page = 1,
    this.perPage = 15,
  });
}

@lazySingleton
class GetVolunteerOpportunitiesPagedUseCase {
  final VolunteerRepository _repository;
  const GetVolunteerOpportunitiesPagedUseCase(this._repository);

  Future<VolunteerOpportunityPage> call(
    GetVolunteerOpportunitiesPagedParams params,
  ) => _repository.getOpportunities(
    memberId: params.memberId,
    page: params.page,
    perPage: params.perPage,
  );
}
