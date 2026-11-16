import 'package:injectable/injectable.dart';
import '../entities/pastoral_visit.dart';
import '../repositories/pastoral_visit_repository.dart';

@lazySingleton
class GetPastoralVisitsUseCase {
  final PastoralVisitRepository _repository;
  const GetPastoralVisitsUseCase(this._repository);

  Future<List<PastoralVisit>> call({required int memberId}) =>
      _repository.getVisits(memberId: memberId);
}
