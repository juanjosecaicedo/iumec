import '../entities/worship_availability.dart';
import '../entities/worship_group.dart';
import '../entities/worship_organizer.dart';
import '../entities/worship_plan_source.dart';
import '../entities/worship_plan_summary.dart';
import '../entities/worship_position.dart';

abstract class WorshipOrganizeRepository {
  Future<List<WorshipPlanSummary>> getPlans(DateTime from, DateTime to);
  Future<List<WorshipPlanSource>> getPlanSources(DateTime from, DateTime to);
  Future<WorshipPlanSummary> createPlan(WorshipPlanSource source);
  Future<WorshipPlanSummary> getPlan(int planId);
  Future<WorshipPlanSummary> publishPlan(int planId);
  Future<void> assign({
    required int planId,
    required int memberId,
    required int positionId,
    int? teamId,
    bool force = false,
  });
  Future<void> removeAssignment(int assignmentId);
  Future<List<WorshipAvailability>> getAvailability(int planId);

  Future<List<WorshipGroup>> getGroups();
  Future<List<WorshipAvailableTeam>> getAvailableTeams();
  Future<WorshipGroup> addGroup(int teamId);
  Future<void> removeGroup(int groupId);

  Future<List<WorshipPosition>> getPositions();
  Future<WorshipPosition> savePosition({
    int? id,
    required String name,
    required bool leadsWorship,
    String? groupName,
  });
  Future<void> deletePosition(int id);

  Future<List<WorshipOrganizer>> getOrganizers();
  Future<void> addOrganizer({
    required int memberId,
    required WorshipOrganizerRole role,
  });
  Future<void> removeOrganizer(int id);
}
