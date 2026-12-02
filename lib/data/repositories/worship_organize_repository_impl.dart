import 'package:injectable/injectable.dart';
import '../../domain/entities/worship_availability.dart';
import '../../domain/entities/worship_group.dart';
import '../../domain/entities/worship_organizer.dart';
import '../../domain/entities/worship_plan_source.dart';
import '../../domain/entities/worship_plan_summary.dart';
import '../../domain/entities/worship_position.dart';
import '../../domain/repositories/worship_organize_repository.dart';
import '../sources/remote/worship_organize_remote_data_source.dart';

@LazySingleton(as: WorshipOrganizeRepository)
class WorshipOrganizeRepositoryImpl implements WorshipOrganizeRepository {
  final WorshipOrganizeRemoteDataSource _remote;
  const WorshipOrganizeRepositoryImpl(this._remote);

  @override
  Future<List<WorshipPlanSummary>> getPlans(DateTime from, DateTime to) =>
      _remote.getPlans(from, to);

  @override
  Future<List<WorshipPlanSource>> getPlanSources(DateTime from, DateTime to) =>
      _remote.getPlanSources(from, to);

  @override
  Future<WorshipPlanSummary> createPlan(WorshipPlanSource source) =>
      _remote.createPlan(source);

  @override
  Future<WorshipPlanSummary> getPlan(int planId) => _remote.getPlan(planId);

  @override
  Future<WorshipPlanSummary> publishPlan(int planId) =>
      _remote.publishPlan(planId);

  @override
  Future<void> assign({
    required int planId,
    required int memberId,
    required int positionId,
    int? teamId,
    bool force = false,
  }) => _remote.assign(
    planId: planId,
    memberId: memberId,
    positionId: positionId,
    teamId: teamId,
    force: force,
  );

  @override
  Future<void> removeAssignment(int assignmentId) =>
      _remote.removeAssignment(assignmentId);

  @override
  Future<List<WorshipAvailability>> getAvailability(int planId) =>
      _remote.getAvailability(planId);

  @override
  Future<List<WorshipGroup>> getGroups() => _remote.getGroups();

  @override
  Future<List<WorshipAvailableTeam>> getAvailableTeams() =>
      _remote.getAvailableTeams();

  @override
  Future<WorshipGroup> addGroup(int teamId) => _remote.addGroup(teamId);

  @override
  Future<void> removeGroup(int groupId) => _remote.removeGroup(groupId);

  @override
  Future<List<WorshipPosition>> getPositions() => _remote.getPositions();

  @override
  Future<WorshipPosition> savePosition({
    int? id,
    required String name,
    required bool leadsWorship,
    String? groupName,
  }) => _remote.savePosition(
    id: id,
    name: name,
    leadsWorship: leadsWorship,
    groupName: groupName,
  );

  @override
  Future<void> deletePosition(int id) => _remote.deletePosition(id);

  @override
  Future<List<WorshipOrganizer>> getOrganizers() => _remote.getOrganizers();

  @override
  Future<void> addOrganizer({
    required int memberId,
    required WorshipOrganizerRole role,
  }) => _remote.addOrganizer(memberId: memberId, role: role);

  @override
  Future<void> removeOrganizer(int id) => _remote.removeOrganizer(id);
}
