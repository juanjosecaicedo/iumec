import 'package:injectable/injectable.dart';
import '../../entities/worship_plan_source.dart';
import '../../entities/worship_plan_summary.dart';
import '../../repositories/worship_organize_repository.dart';

@lazySingleton
class CreateSchedulePlanUseCase {
  final WorshipOrganizeRepository _repository;
  const CreateSchedulePlanUseCase(this._repository);

  Future<WorshipPlanSummary> call(WorshipPlanSource source) =>
      _repository.createPlan(source);
}
