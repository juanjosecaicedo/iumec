import 'package:injectable/injectable.dart';
import '../../../domain/entities/worship_plan_detail.dart';
import '../../../domain/entities/worship_setlist_item.dart';
import '../../../domain/entities/worship_song_option.dart';
import '../../models/worship_plan_detail_model.dart';
import 'worship_api.dart';

@lazySingleton
class WorshipPlanRemoteDataSource {
  final WorshipApi _api;
  const WorshipPlanRemoteDataSource(this._api);

  Future<WorshipPlanDetail> getPlan(int planId) async =>
      planDetailFromJson(await _api.get('worship/plans/$planId'));

  Future<WorshipPlanDetail> saveSetlist(
    int planId,
    List<WorshipSetlistItem> items,
  ) async => planDetailFromJson(
    await _api.put(
      'worship/plans/$planId/setlist',
      body: {'items': items.map((i) => i.toRequestJson()).toList()},
    ),
  );

  Future<void> publishPlan(int planId) async {
    await _api.post('worship/plans/$planId/publish');
  }

  Future<void> deletePlan(int planId) async {
    await _api.delete('worship/plans/$planId');
  }

  Future<List<WorshipSongOption>> searchSongs(String query) async =>
      songOptionsFromJson(
        await _api.get(
          'worship/songs',
          query: {
            'scope': 'own',
            'per_page': '30',
            if (query.trim().isNotEmpty) 'search': query.trim(),
          },
        ),
      );
}
