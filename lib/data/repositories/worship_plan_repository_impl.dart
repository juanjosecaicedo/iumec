import 'package:injectable/injectable.dart';
import '../../domain/entities/worship_plan_detail.dart';
import '../../domain/entities/worship_setlist_item.dart';
import '../../domain/entities/worship_song_option.dart';
import '../../domain/repositories/worship_plan_repository.dart';
import '../sources/remote/worship_plan_remote_data_source.dart';

@LazySingleton(as: WorshipPlanRepository)
class WorshipPlanRepositoryImpl implements WorshipPlanRepository {
  final WorshipPlanRemoteDataSource _remote;
  const WorshipPlanRepositoryImpl(this._remote);

  @override
  Future<WorshipPlanDetail> getPlan(int planId) => _remote.getPlan(planId);

  @override
  Future<WorshipPlanDetail> saveSetlist(
    int planId,
    List<WorshipSetlistItem> items,
  ) => _remote.saveSetlist(planId, items);

  @override
  Future<void> publishPlan(int planId) => _remote.publishPlan(planId);

  @override
  Future<void> deletePlan(int planId) => _remote.deletePlan(planId);

  @override
  Future<List<WorshipSongOption>> searchSongs(String query) =>
      _remote.searchSongs(query);
}
