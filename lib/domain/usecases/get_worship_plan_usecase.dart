import 'package:injectable/injectable.dart';
import '../entities/worship_plan_detail.dart';
import '../repositories/worship_plan_repository.dart';

@lazySingleton
class GetWorshipPlanUseCase {
  final WorshipPlanRepository _repository;
  const GetWorshipPlanUseCase(this._repository);

  Future<WorshipPlanDetail> call(int planId) => _repository.getPlan(planId);
}
