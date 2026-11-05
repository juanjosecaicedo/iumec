import 'package:injectable/injectable.dart';
import '../entities/church_planning_result.dart';
import '../repositories/church_repository.dart';

@lazySingleton
class GetChurchPlanningUseCase {
  final ChurchRepository _repository;
  const GetChurchPlanningUseCase(this._repository);

  Future<ChurchPlanningResult> call({
    required int churchId,
    required String documentNumber,
    int? year,
    int? month,
  }) =>
      _repository.getChurchPlanning(
        churchId: churchId,
        documentNumber: documentNumber,
        year: year,
        month: month,
      );
}

