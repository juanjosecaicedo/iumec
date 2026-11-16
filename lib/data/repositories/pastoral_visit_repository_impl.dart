import 'package:injectable/injectable.dart';
import '../../domain/entities/pastoral_visit.dart';
import '../../domain/repositories/pastoral_visit_repository.dart';
import '../sources/remote/pastoral_visit_remote_data_source.dart';

@LazySingleton(as: PastoralVisitRepository)
class PastoralVisitRepositoryImpl implements PastoralVisitRepository {
  final PastoralVisitRemoteDataSource _remote;
  const PastoralVisitRepositoryImpl(this._remote);

  @override
  Future<List<PastoralVisit>> getVisits({required int memberId}) =>
      _remote.getVisits(memberId: memberId);

  @override
  Future<PastoralVisit> createVisit(CreatePastoralVisitParams params) =>
      _remote.createVisit(params);
}
