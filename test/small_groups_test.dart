import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/data/models/small_group_model.dart';
import 'package:iumec/data/sources/remote/small_group_remote_data_source.dart';
import 'package:iumec/domain/entities/small_group.dart';

void main() {
  test('SmallGroupRemoteDataSource parses list, join, and recordSession',
      () async {
    final client = MockClient((req) async {
      if (req.url.path == '/api/v1/public/member/small-groups') {
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': '2',
                'type': 'small_groups',
                'attributes': {
                  'church_id': 1,
                  'name': 'Célula Esperanza',
                  'meeting_day': 'wednesday',
                  'meeting_time': '19:00',
                  'is_open': true,
                  'members_count': 8,
                  'is_leader': true,
                  'my_membership_status': 'active',
                },
              },
            ],
            'meta': {'current_page': 1, 'last_page': 1, 'total': 1},
          }),
          200,
        );
      }
      if (req.url.path.endsWith('/join')) {
        return http.Response(
          jsonEncode({
            'data': {
              'id': '2',
              'type': 'small_groups',
              'attributes': {
                'church_id': 1,
                'name': 'Célula Esperanza',
                'my_membership_status': 'pending',
              },
            },
          }),
          201,
        );
      }
      return http.Response(
        jsonEncode({
          'data': {
            'id': '11',
            'type': 'small_group_sessions',
            'attributes': {
              'date': '2026-11-15',
              'topic': 'La Fe',
              'visitors_count': 2,
            },
          },
        }),
        201,
      );
    });

    final ds = SmallGroupRemoteDataSource(client);
    final page = await ds.getSmallGroups(memberId: 5);
    expect(page.items.single, isA<SmallGroupModel>());
    expect(page.items.single.name, 'Célula Esperanza');
    expect(page.items.single.isLeader, isTrue);

    final joined = await ds.joinSmallGroup(smallGroupId: 2, memberId: 5);
    expect(joined.isMemberPending, isTrue);

    final session = await ds.recordSession(
      const RecordSmallGroupSessionParams(
        smallGroupId: 2,
        memberId: 5,
        date: '2026-11-15',
        topic: 'La Fe',
        visitorsCount: 2,
      ),
    );
    expect(session.topic, 'La Fe');
    expect(session.visitorsCount, 2);
  });
}
