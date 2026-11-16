import 'package:injectable/injectable.dart';
import '../entities/reading_plan.dart';
import '../repositories/reading_plan_repository.dart';

@lazySingleton
class StartReadingPlanUseCase {
  final ReadingPlanRepository _repository;
  const StartReadingPlanUseCase(this._repository);

  Future<ReadingPlan> call({
    required int readingPlanId,
    required int memberId,
  }) => _repository.startReadingPlan(
        readingPlanId: readingPlanId,
        memberId: memberId,
      );
}
