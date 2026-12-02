import 'package:injectable/injectable.dart';
import '../../entities/worship_plan_summary.dart';
import '../../repositories/worship_organize_repository.dart';

@lazySingleton
class ListSchedulePlansUseCase {
  final WorshipOrganizeRepository _repository;
  const ListSchedulePlansUseCase(this._repository);

  Future<List<WorshipPlanSummary>> call(DateTime from, DateTime to) =>
      _repository.getPlans(from, to);
}
