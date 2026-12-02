import 'package:injectable/injectable.dart';
import '../../entities/worship_plan_summary.dart';
import '../../repositories/worship_organize_repository.dart';

@lazySingleton
class LoadSchedulePlanUseCase {
  final WorshipOrganizeRepository _repository;
  const LoadSchedulePlanUseCase(this._repository);

  Future<WorshipPlanSummary> call(int planId) => _repository.getPlan(planId);
}
