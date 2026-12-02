import 'package:injectable/injectable.dart';
import '../repositories/worship_plan_repository.dart';

@lazySingleton
class DeleteWorshipPlanUseCase {
  final WorshipPlanRepository _repository;
  const DeleteWorshipPlanUseCase(this._repository);

  Future<void> call(int planId) => _repository.deletePlan(planId);
}
