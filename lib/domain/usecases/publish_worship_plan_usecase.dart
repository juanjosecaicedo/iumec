import 'package:injectable/injectable.dart';
import '../repositories/worship_plan_repository.dart';

@lazySingleton
class PublishWorshipPlanUseCase {
  final WorshipPlanRepository _repository;
  const PublishWorshipPlanUseCase(this._repository);

  Future<void> call(int planId) => _repository.publishPlan(planId);
}
