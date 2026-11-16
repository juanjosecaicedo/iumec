import 'package:injectable/injectable.dart';
import '../entities/reading_plan.dart';
import '../repositories/reading_plan_repository.dart';

@lazySingleton
class CompleteReadingPlanDayUseCase {
  final ReadingPlanRepository _repository;
  const CompleteReadingPlanDayUseCase(this._repository);

  Future<ReadingPlan> call({
    required int readingPlanId,
    required int dayId,
    required int memberId,
    String? personalNote,
  }) => _repository.completeDay(
        readingPlanId: readingPlanId,
        dayId: dayId,
        memberId: memberId,
        personalNote: personalNote,
      );
}
