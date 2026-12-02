import 'package:injectable/injectable.dart';
import '../../../core/errors/failures.dart';
import '../../../core/utils/worship_date_format.dart';
import '../../../domain/entities/worship_availability.dart';
import '../../../domain/entities/worship_conflict.dart';
import '../../../domain/entities/worship_group.dart';
import '../../../domain/entities/worship_organizer.dart';
import '../../../domain/entities/worship_plan_source.dart';
import '../../../domain/entities/worship_plan_summary.dart';
import '../../../domain/entities/worship_position.dart';
import '../../models/worship_conflict_model.dart';
import '../../models/worship_organize_json.dart';
import '../../models/worship_plan_model.dart';
import '../../models/worship_setup_model.dart';
import 'worship_api.dart';

@lazySingleton
class WorshipOrganizeRemoteDataSource {
  final WorshipApi _api;
  const WorshipOrganizeRemoteDataSource(this._api);

  Map<String, String> _range(DateTime from, DateTime to) => {
    'from': toWorshipApiDate(from),
    'to': toWorshipApiDate(to),
  };

  Map<String, dynamic> _data(Map<String, dynamic> body) =>
      body['data'] is Map<String, dynamic>
      ? body['data'] as Map<String, dynamic>
      : body;

  static const _maxPages = 10;

  Future<List<WorshipPlanSummary>> getPlans(DateTime from, DateTime to) async {
    final result = <WorshipPlanSummary>[];
    for (var page = 1; page <= _maxPages; page++) {
      final body = await _api.get(
        'worship/plans',
        query: {..._range(from, to), 'page': '$page', 'per_page': '100'},
      );
      result.addAll(organizeItems(body).map(WorshipPlanModel.fromJson));
      final meta = body['meta'];
      final last = meta is Map ? int.tryParse('${meta['last_page']}') ?? 1 : 1;
      if (page >= last) break;
    }
    return result;
  }

  Future<List<WorshipPlanSource>> getPlanSources(
    DateTime from,
    DateTime to,
  ) async {
    final body = await _api.get(
      'worship/plan-sources',
      query: _range(from, to),
    );
    return organizeItems(body).map(WorshipPlanModel.source).toList();
  }

  Future<WorshipPlanSummary> createPlan(WorshipPlanSource source) async {
    final body = await _api.post(
      'worship/plans',
      body: source.isEvent
          ? {'event_id': source.eventId}
          : {'service_id': source.serviceId, 'date': source.date},
    );
    return WorshipPlanModel.fromJson(_data(body));
  }

  Future<WorshipPlanSummary> getPlan(int planId) async =>
      WorshipPlanModel.fromJson(_data(await _api.get('worship/plans/$planId')));

  Future<WorshipPlanSummary> publishPlan(int planId) async =>
      WorshipPlanModel.fromJson(
        _data(await _api.post('worship/plans/$planId/publish')),
      );

  Future<void> assign({
    required int planId,
    required int memberId,
    required int positionId,
    int? teamId,
    bool force = false,
  }) async {
    try {
      await _api.post(
        'worship/plans/$planId/assignments',
        body: {
          'member_id': memberId,
          'worship_position_id': positionId,
          'worship_team_id': ?teamId,
          if (force) 'force': true,
        },
      );
    } on ConflictFailure catch (f) {
      throw WorshipScheduleConflict(
        f.message,
        f.details.map(WorshipConflictModel.conflict).toList(),
      );
    }
  }

  Future<void> removeAssignment(int id) =>
      _api.delete('worship/assignments/$id');

  Future<List<WorshipAvailability>> getAvailability(int planId) async =>
      organizeItems(
        await _api.get('worship/plans/$planId/availability'),
      ).map(WorshipConflictModel.availability).toList();

  Future<List<WorshipGroup>> getGroups() async => organizeItems(
    await _api.get('worship/teams'),
  ).map(WorshipSetupModel.group).toList();

  Future<List<WorshipAvailableTeam>> getAvailableTeams() async => organizeItems(
    await _api.get('worship/teams/available'),
  ).map(WorshipSetupModel.availableTeam).toList();

  Future<WorshipGroup> addGroup(int teamId) async => WorshipSetupModel.group(
    _data(await _api.post('worship/teams', body: {'team_id': teamId})),
  );

  Future<void> removeGroup(int id) => _api.delete('worship/teams/$id');

  Future<List<WorshipPosition>> getPositions() async => organizeItems(
    await _api.get('worship/positions'),
  ).map(WorshipSetupModel.position).toList();

  Future<WorshipPosition> savePosition({
    int? id,
    required String name,
    required bool leadsWorship,
    String? groupName,
  }) async {
    final body = {
      'name': name,
      'leads_worship': leadsWorship,
      'group_name': groupName,
    };
    final res = id == null
        ? await _api.post('worship/positions', body: body)
        : await _api.patch('worship/positions/$id', body: body);
    return WorshipSetupModel.position(_data(res));
  }

  Future<void> deletePosition(int id) => _api.delete('worship/positions/$id');

  Future<List<WorshipOrganizer>> getOrganizers() async => organizeItems(
    await _api.get('worship/organizers'),
  ).map(WorshipSetupModel.organizer).whereType<WorshipOrganizer>().toList();

  Future<void> addOrganizer({
    required int memberId,
    required WorshipOrganizerRole role,
  }) => _api.post(
    'worship/organizers',
    body: {'member_id': memberId, 'role': role.value},
  );

  Future<void> removeOrganizer(int id) => _api.delete('worship/organizers/$id');
}
