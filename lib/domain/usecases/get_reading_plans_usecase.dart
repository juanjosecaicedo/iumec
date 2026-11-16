import 'package:injectable/injectable.dart';
import '../entities/reading_plan.dart';
import '../repositories/reading_plan_repository.dart';

@lazySingleton
class GetReadingPlansUseCase {
  final ReadingPlanRepository _repository;
  const GetReadingPlansUseCase(this._repository);

  Future<ReadingPlanPage> call({
    required int memberId,
    bool mine = false,
    String? category,
    String? search,
    int page = 1,
    int perPage = 15,
  }) => _repository.getReadingPlans(
        memberId: memberId,
        mine: mine,
        category: category,
        search: search,
        page: page,
        perPage: perPage,
      );
}
