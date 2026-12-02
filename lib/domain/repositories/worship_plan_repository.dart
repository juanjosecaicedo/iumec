import '../entities/worship_plan_detail.dart';
import '../entities/worship_setlist_item.dart';
import '../entities/worship_song_option.dart';

abstract class WorshipPlanRepository {
  Future<WorshipPlanDetail> getPlan(int planId);

  /// Replaces the whole setlist, in order, and returns the updated plan.
  Future<WorshipPlanDetail> saveSetlist(
    int planId,
    List<WorshipSetlistItem> items,
  );

  Future<void> publishPlan(int planId);

  Future<void> deletePlan(int planId);

  /// Songs of the church itself (never the shared library of other churches).
  Future<List<WorshipSongOption>> searchSongs(String query);
}
