import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/data/models/worship_conflict_model.dart';
import 'package:iumec/data/models/worship_plan_model.dart';
import 'package:iumec/data/models/worship_setup_model.dart';
import 'package:iumec/data/sources/remote/worship_api.dart';
import 'package:iumec/data/sources/remote/worship_organize_remote_data_source.dart';
import 'package:iumec/domain/entities/worship_availability.dart';
import 'package:iumec/domain/entities/worship_conflict.dart';
import 'package:iumec/domain/entities/worship_organizer.dart';
import 'package:iumec/domain/entities/worship_plan_summary.dart';

void main() {
  test('plan with assignments and a source parse', () {
    final plan = WorshipPlanModel.fromJson({
      'id': '12',
      'type': 'worship_plans',
      'attributes': {
        'title': 'Culto dominical',
        'starts_at': '2026-12-13 10:00:00',
        'ends_at': null,
        'status': 'draft',
        'assignments': [
          {
            'id': 4,
            'member_id': 7,
            'full_name': 'Sara Martínez',
            'worship_position_id': 1,
            'position_name': 'Voz principal',
            'leads_worship': true,
            'worship_team_id': null,
            'status': 'pending',
          },
        ],
      },
    });
    expect(plan.id, 12);
    expect(plan.state, WorshipPlanState.draft);
    expect(plan.startsAt, DateTime(2026, 12, 13, 10));
    expect(plan.peopleIn(1).single.leadsWorship, isTrue);
    expect(plan.assignmentsCount, 1);

    final source = WorshipPlanModel.source({
      'type': 'service',
      'event_id': null,
      'service_id': 3,
      'date': '2026-12-20',
      'title': 'Culto',
      'starts_at': '2026-12-20 10:00:00',
    });
    expect(source.isEvent, isFalse);
    expect(source.serviceId, 3);
  });

  test('positions, groups and organizers parse', () {
    final pos = WorshipSetupModel.position({
      'id': '1',
      'attributes': {'name': 'Coros', 'leads_worship': false, 'sort_order': 2},
    });
    expect(pos.name, 'Coros');
    final group = WorshipSetupModel.group({
      'id': '5',
      'attributes': {
        'team_id': 9,
        'name': 'Alabanza Domingo',
        'members': [
          {'member_id': 10, 'full_name': 'Lucía Pardo', 'is_leader': true},
        ],
      },
    });
    expect(group.id, 5);
    expect(group.members.single.isLeader, isTrue);
    final org = WorshipSetupModel.organizer({
      'id': '2',
      'attributes': {
        'member_id': 3,
        'full_name': 'Mario Gil',
        'role': 'music_director',
      },
    });
    expect(org!.role, WorshipOrganizerRole.musicDirector);
    expect(
      WorshipSetupModel.organizer({
        'id': '3',
        'attributes': {'role': 'otro'},
      }),
      isNull,
    );
    expect(pos.groupName, isNull);
    final voice = WorshipSetupModel.position({
      'id': '2',
      'attributes': {'name': 'Voz principal', 'group_name': 'Voz'},
    });
    expect(voice.groupName, 'Voz');
  });

  test('availability parses the three statuses', () {
    final list = [
      {'member_id': 1, 'status': 'available', 'detail': null},
      {'member_id': 2, 'status': 'unavailable', 'detail': 'viaje'},
      {
        'member_id': 3,
        'status': 'busy',
        'detail': 'Ensayo',
        'starts_at': '2026-12-13 10:00:00',
        'ends_at': '2026-12-13 12:00:00',
      },
    ].map(WorshipConflictModel.availability).toList();
    expect(list[0].status, WorshipAvailabilityStatus.available);
    expect(list[1].detail, 'viaje');
    expect(list[2].status, WorshipAvailabilityStatus.busy);
    expect(list[2].startsAt, DateTime(2026, 12, 13, 10));
  });

  test('availability and position saving use the right requests', () async {
    final seen = <String>[];
    final client = MockClient((req) async {
      seen.add('${req.method} ${req.url.path}');
      if (req.method == 'GET') {
        return http.Response(
          jsonEncode({
            'data': [
              {'member_id': 4, 'status': 'busy', 'detail': 'Culto'},
            ],
          }),
          200,
        );
      }
      expect(jsonDecode(req.body), {
        'name': 'Coros',
        'leads_worship': false,
        'group_name': 'Voz',
      });
      return http.Response(
        jsonEncode({
          'data': {
            'id': '2',
            'attributes': {'name': 'Coros', 'group_name': 'Voz'},
          },
        }),
        200,
      );
    });
    final source = WorshipOrganizeRemoteDataSource(WorshipApi(client));
    final out = await source.getAvailability(7);
    expect(out.single.status, WorshipAvailabilityStatus.busy);
    final saved = await source.savePosition(
      id: 2,
      name: 'Coros',
      leadsWorship: false,
      groupName: 'Voz',
    );
    expect(saved.groupName, 'Voz');
    expect(seen, [
      'GET /api/v1/public/member/worship/plans/7/availability',
      'PATCH /api/v1/public/member/worship/positions/2',
    ]);
  });

  test('assign maps a 409 to a conflict and sends force', () async {
    final bodies = <Map<String, dynamic>>[];
    final client = MockClient((req) async {
      expect(req.url.path, '/api/v1/public/member/worship/plans/1/assignments');
      bodies.add(jsonDecode(req.body) as Map<String, dynamic>);
      if (bodies.last['force'] == true) {
        return http.Response(jsonEncode({'data': {}}), 201);
      }
      return http.Response(
        jsonEncode({
          'message': 'Conflicto',
          'conflicts': [
            {
              'type': 'unavailable',
              'starts_at': '2026-12-13 00:00:00',
              'ends_at': '2026-12-13 23:00:00',
              'detail': 'viaje',
            },
            {
              'type': 'busy',
              'starts_at': '2026-12-13 09:00:00',
              'ends_at': '2026-12-13 11:00:00',
              'detail': 'Ensayo',
            },
          ],
        }),
        409,
      );
    });
    final source = WorshipOrganizeRemoteDataSource(WorshipApi(client));
    try {
      await source.assign(planId: 1, memberId: 10, positionId: 2, teamId: 5);
      fail('should throw');
    } on WorshipScheduleConflict catch (c) {
      expect(c.conflicts.first.type, WorshipConflictType.unavailable);
      expect(c.conflicts.last.type, WorshipConflictType.busy);
      expect(c.conflicts.first.detail, 'viaje');
    }
    await source.assign(
      planId: 1,
      memberId: 10,
      positionId: 2,
      teamId: 5,
      force: true,
    );
    expect(bodies.first, {
      'member_id': 10,
      'worship_position_id': 2,
      'worship_team_id': 5,
    });
    expect(bodies.last['force'], true);
  });
}
