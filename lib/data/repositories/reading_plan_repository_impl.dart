import 'package:injectable/injectable.dart';
import '../../domain/entities/reading_plan.dart';
import '../../domain/repositories/reading_plan_repository.dart';
import '../sources/remote/reading_plan_remote_data_source.dart';

@LazySingleton(as: ReadingPlanRepository)
class ReadingPlanRepositoryImpl implements ReadingPlanRepository {
  final ReadingPlanRemoteDataSource _remote;
  const ReadingPlanRepositoryImpl(this._remote);

  @override
  Future<ReadingPlanPage> getReadingPlans({
    required int memberId,
    bool mine = false,
    String? category,
    String? search,
    int page = 1,
    int perPage = 15,
  }) => _remote.getReadingPlans(
        memberId: memberId,
        mine: mine,
        category: category,
        search: search,
        page: page,
        perPage: perPage,
      );

  @override
  Future<ReadingPlan> getReadingPlanDetail({
    required int readingPlanId,
    required int memberId,
  }) => _remote.getReadingPlanDetail(
        readingPlanId: readingPlanId,
        memberId: memberId,
      );

  @override
  Future<ReadingPlan> startReadingPlan({
    required int readingPlanId,
    required int memberId,
  }) => _remote.startReadingPlan(
        readingPlanId: readingPlanId,
        memberId: memberId,
      );

  @override
  Future<ReadingPlan> completeDay({
    required int readingPlanId,
    required int dayId,
    required int memberId,
    String? personalNote,
  }) => _remote.completeDay(
        readingPlanId: readingPlanId,
        dayId: dayId,
        memberId: memberId,
        personalNote: personalNote,
      );
}
