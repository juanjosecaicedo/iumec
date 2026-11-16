import 'package:injectable/injectable.dart';
import '../entities/pastoral_visit.dart';
import '../repositories/pastoral_visit_repository.dart';

@lazySingleton
class CreatePastoralVisitUseCase {
  final PastoralVisitRepository _repository;
  const CreatePastoralVisitUseCase(this._repository);

  Future<PastoralVisit> call(CreatePastoralVisitParams params) =>
      _repository.createVisit(params);
}
