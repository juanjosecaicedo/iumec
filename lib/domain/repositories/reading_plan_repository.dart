import '../entities/reading_plan.dart';

abstract class ReadingPlanRepository {
  Future<ReadingPlanPage> getReadingPlans({
    required int memberId,
    bool mine = false,
    String? category,
    String? search,
    int page = 1,
    int perPage = 15,
  });

  Future<ReadingPlan> getReadingPlanDetail({
    required int readingPlanId,
    required int memberId,
  });

  Future<ReadingPlan> startReadingPlan({
    required int readingPlanId,
    required int memberId,
  });

  Future<ReadingPlan> completeDay({
    required int readingPlanId,
    required int dayId,
    required int memberId,
    String? personalNote,
  });
}
