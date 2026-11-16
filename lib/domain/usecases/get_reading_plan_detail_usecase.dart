import 'package:injectable/injectable.dart';
import '../entities/reading_plan.dart';
import '../repositories/reading_plan_repository.dart';

@lazySingleton
class GetReadingPlanDetailUseCase {
  final ReadingPlanRepository _repository;
  const GetReadingPlanDetailUseCase(this._repository);

  Future<ReadingPlan> call({
    required int readingPlanId,
    required int memberId,
  }) => _repository.getReadingPlanDetail(
        readingPlanId: readingPlanId,
        memberId: memberId,
      );
}
