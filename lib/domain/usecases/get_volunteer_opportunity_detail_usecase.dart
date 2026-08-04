import '../entities/volunteer_opportunity.dart';
import '../repositories/volunteer_repository.dart';

class GetVolunteerOpportunityDetailUseCase {
  final VolunteerRepository _repository;
  const GetVolunteerOpportunityDetailUseCase(this._repository);

  Future<VolunteerOpportunity> call({required int id, required int memberId}) =>
      _repository.getOpportunityDetail(id: id, memberId: memberId);
}
