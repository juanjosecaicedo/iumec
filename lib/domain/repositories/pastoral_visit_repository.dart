import '../entities/pastoral_visit.dart';

abstract class PastoralVisitRepository {
  Future<List<PastoralVisit>> getVisits({required int memberId});
  Future<PastoralVisit> createVisit(CreatePastoralVisitParams params);
}
