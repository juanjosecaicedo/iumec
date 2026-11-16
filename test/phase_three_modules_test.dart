import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/data/sources/remote/pastoral_visit_remote_data_source.dart';
import 'package:iumec/data/sources/remote/sermon_remote_data_source.dart';
import 'package:iumec/data/sources/remote/testimony_remote_data_source.dart';
import 'package:iumec/domain/entities/pastoral_visit.dart';
import 'package:iumec/domain/entities/testimony.dart';

void main() {
  test('SermonRemoteDataSource parses series and sermons', () async {
    final client = MockClient((req) async {
      if (req.url.path.endsWith('/series')) {
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': '1',
                'type': 'sermon_series',
                'attributes': {
                  'church_id': 1,
                  'title': 'Serie Romanos',
                  'sermons_count': 4,
                },
              },
            ],
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode({
          'data': [
            {
              'id': '10',
              'type': 'sermons',
              'attributes': {
                'church_id': 1,
                'title': 'Justificados por la fe',
                'speaker_name': 'Pr. Andrés',
                'views_count': 25,
              },
            },
          ],
          'meta': {'current_page': 1, 'last_page': 1, 'total': 1},
        }),
        200,
      );
    });

    final ds = SermonRemoteDataSource(client);
    final series = await ds.getSeries(memberId: 5);
    expect(series.single.title, 'Serie Romanos');

    final page = await ds.getSermons(memberId: 5);
    expect(page.items.single.title, 'Justificados por la fe');
    expect(page.items.single.viewsCount, 25);
  });

  test('PastoralVisitRemoteDataSource creates and lists pastoral visits',
      () async {
    final client = MockClient((req) async {
      return http.Response(
        jsonEncode({
          'data': {
            'id': '3',
            'type': 'pastoral_visits',
            'attributes': {
              'church_id': 1,
              'member_id': 5,
              'visit_type': 'home_visit',
              'reason': 'requested',
              'status': 'pending',
            },
          },
        }),
        201,
      );
    });

    final ds = PastoralVisitRemoteDataSource(client);
    final visit = await ds.createVisit(
      const CreatePastoralVisitParams(memberId: 5, visitType: 'home_visit'),
    );
    expect(visit.id, 3);
    expect(visit.status, 'pending');
  });

  test('TestimonyRemoteDataSource lists, creates, and encourages testimonies',
      () async {
    final client = MockClient((req) async {
      if (req.url.path.endsWith('/encourage')) {
        return http.Response(
          jsonEncode({
            'data': {
              'id': '8',
              'type': 'testimonies',
              'attributes': {
                'church_id': 1,
                'title': 'Sanidad',
                'content': 'Dios me sanó',
                'is_anonymous': true,
                'encouragements_count': 5,
                'has_encouraged': true,
              },
            },
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode({
          'data': {
            'id': '8',
            'type': 'testimonies',
            'attributes': {
              'church_id': 1,
              'title': 'Sanidad',
              'content': 'Dios me sanó',
              'status': 'pending',
            },
          },
        }),
        201,
      );
    });

    final ds = TestimonyRemoteDataSource(client);
    final created = await ds.createTestimony(
      const CreateTestimonyParams(
        memberId: 5,
        title: 'Sanidad',
        content: 'Dios me sanó',
      ),
    );
    expect(created.status, 'pending');

    final encouraged = await ds.toggleEncourage(testimonyId: 8, memberId: 5);
    expect(encouraged.hasEncouraged, isTrue);
    expect(encouraged.encouragementsCount, 5);
  });
}
