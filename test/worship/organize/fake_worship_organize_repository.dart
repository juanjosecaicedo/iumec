import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/domain/entities/worship_availability.dart';
import 'package:iumec/domain/entities/worship_conflict.dart';
import 'package:iumec/domain/entities/worship_group.dart';
import 'package:iumec/domain/entities/worship_organizer.dart';
import 'package:iumec/domain/entities/worship_plan_source.dart';
import 'package:iumec/domain/entities/worship_plan_summary.dart';
import 'package:iumec/domain/entities/worship_position.dart';
import 'package:iumec/domain/repositories/worship_organize_repository.dart';

final sunday = DateTime(2026, 12, 13, 10);

class FakeWorshipOrganizeRepository implements WorshipOrganizeRepository {
  List<WorshipPlanSummary> plans = [
    WorshipPlanSummary(
      id: 1,
      title: 'Culto dominical',
      startsAt: sunday,
      assignmentsCount: 1,
    ),
  ];
  List<WorshipPlanSource> sources = [
    WorshipPlanSource(
      isEvent: false,
      serviceId: 3,
      date: '2026-12-20',
      title: 'Culto',
      startsAt: DateTime(2026, 12, 20, 10),
    ),
  ];
  List<WorshipPosition> positions = const [
    WorshipPosition(
      id: 1,
      name: 'Voz principal',
      leadsWorship: true,
      groupName: 'Voz',
    ),
    WorshipPosition(id: 2, name: 'Coros', groupName: 'Voz'),
    WorshipPosition(id: 3, name: 'Batería'),
  ];
  List<WorshipGroup> groups = const [
    WorshipGroup(
      id: 5,
      teamId: 9,
      name: 'Alabanza Domingo',
      members: [
        WorshipGroupMember(memberId: 10, fullName: 'Lucía Pardo'),
        WorshipGroupMember(memberId: 11, fullName: 'Beto Rojas'),
        WorshipGroupMember(memberId: 12, fullName: 'Óscar Vega'),
      ],
    ),
  ];
  List<WorshipOrganizer> organizers = const [
    WorshipOrganizer(
      id: 1,
      memberId: 10,
      fullName: 'Diana Peña',
      role: WorshipOrganizerRole.administrativeDirector,
    ),
  ];
  List<WorshipAvailability> availability = [
    const WorshipAvailability(
      memberId: 10,
      status: WorshipAvailabilityStatus.unavailable,
      detail: 'viaje',
    ),
    const WorshipAvailability(memberId: 11),
    WorshipAvailability(
      memberId: 12,
      status: WorshipAvailabilityStatus.busy,
      detail: 'Ensayo general',
      startsAt: DateTime(2026, 12, 13, 10),
    ),
  ];
  final people = <WorshipScheduledPerson>[];
  final calls = <String>[];
  bool conflictOnFirstAssign = true;
  bool failDelete = false;

  WorshipPlanSummary get _plan => WorshipPlanSummary(
    id: 1,
    title: 'Culto dominical',
    startsAt: sunday,
    people: List.of(people),
    assignmentsCount: people.length,
  );

  @override
  Future<List<WorshipPlanSummary>> getPlans(DateTime from, DateTime to) async =>
      plans;
  @override
  Future<List<WorshipPlanSource>> getPlanSources(
    DateTime from,
    DateTime to,
  ) async => sources;
  @override
  Future<WorshipPlanSummary> createPlan(WorshipPlanSource source) async =>
      _plan;
  @override
  Future<WorshipPlanSummary> getPlan(int planId) async => _plan;
  @override
  Future<WorshipPlanSummary> publishPlan(int planId) async {
    calls.add('publish');
    return WorshipPlanSummary(
      id: 1,
      title: 'Culto dominical',
      startsAt: sunday,
      state: WorshipPlanState.published,
    );
  }

  @override
  Future<void> assign({
    required int planId,
    required int memberId,
    required int positionId,
    int? teamId,
    bool force = false,
  }) async {
    calls.add('assign:$memberId:$force');
    if (conflictOnFirstAssign && !force && memberId == 10) {
      throw const WorshipScheduleConflict('conflicto', [
        WorshipConflict(type: WorshipConflictType.unavailable, detail: 'viaje'),
      ]);
    }
    people.add(
      WorshipScheduledPerson(
        id: people.length + 1,
        memberId: memberId,
        fullName: switch (memberId) {
          10 => 'Lucía Pardo',
          12 => 'Óscar Vega',
          _ => 'Beto Rojas',
        },
        positionId: positionId,
        positionName: 'Coros',
      ),
    );
  }

  @override
  Future<void> removeAssignment(int assignmentId) async =>
      people.removeWhere((p) => p.id == assignmentId);
  @override
  Future<List<WorshipAvailability>> getAvailability(int planId) async =>
      availability;
  @override
  Future<List<WorshipGroup>> getGroups() async => groups;
  @override
  Future<List<WorshipAvailableTeam>> getAvailableTeams() async => const [
    WorshipAvailableTeam(id: 2, name: 'Jóvenes'),
  ];
  @override
  Future<WorshipGroup> addGroup(int teamId) async =>
      const WorshipGroup(id: 6, teamId: 2, name: 'Jóvenes');
  @override
  Future<void> removeGroup(int groupId) async {}
  @override
  Future<List<WorshipPosition>> getPositions() async => positions;
  @override
  Future<WorshipPosition> savePosition({
    int? id,
    required String name,
    required bool leadsWorship,
    String? groupName,
  }) async {
    calls.add('save:$name:$leadsWorship:$groupName');
    return WorshipPosition(
      id: id ?? 9,
      name: name,
      leadsWorship: leadsWorship,
      groupName: groupName,
    );
  }

  @override
  Future<void> deletePosition(int id) async {
    if (failDelete) {
      throw const ValidationFailure(
        'en uso',
        fieldErrors: {
          'position': ['La posición está en uso.'],
        },
      );
    }
    positions = positions.where((p) => p.id != id).toList();
  }

  @override
  Future<List<WorshipOrganizer>> getOrganizers() async => organizers;
  @override
  Future<void> addOrganizer({
    required int memberId,
    required WorshipOrganizerRole role,
  }) async {
    calls.add('addOrganizer:$memberId:${role.value}');
  }

  @override
  Future<void> removeOrganizer(int id) async =>
      calls.add('removeOrganizer:$id');
}
