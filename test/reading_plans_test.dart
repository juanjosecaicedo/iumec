import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/data/models/reading_plan_model.dart';
import 'package:iumec/data/sources/remote/reading_plan_remote_data_source.dart';

void main() {
  test('ReadingPlanRemoteDataSource parses plans, start, and completeDay',
      () async {
    final client = MockClient((req) async {
      if (req.url.path == '/api/v1/public/member/reading-plans') {
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': '1',
                'type': 'reading_plans',
                'attributes': {
                  'title': 'Salmos de Paz',
                  'duration_days': 7,
                  'category': 'devotional',
                  'is_enrolled': true,
                  'streak_days': 3,
                  'progress_percentage': 42,
                },
              },
            ],
            'meta': {'current_page': 1, 'last_page': 1, 'total': 1},
          }),
          200,
        );
      }
      if (req.url.path.endsWith('/complete')) {
        return http.Response(
          jsonEncode({
            'data': {
              'id': '1',
              'type': 'reading_plans',
              'attributes': {
                'title': 'Salmos de Paz',
                'duration_days': 7,
                'category': 'devotional',
                'is_enrolled': true,
                'streak_days': 4,
                'progress_percentage': 100,
                'completed_at': '2026-11-15T23:00:00Z',
              },
            },
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode({
          'data': {
            'id': '1',
            'type': 'reading_plans',
            'attributes': {
              'title': 'Salmos de Paz',
              'duration_days': 7,
              'category': 'devotional',
              'is_enrolled': true,
              'completed_day_ids': [10],
              'days': [
                {
                  'id': '10',
                  'type': 'reading_plan_days',
                  'attributes': {
                    'reading_plan_id': 1,
                    'day_number': 1,
                    'title': 'El Señor es mi pastor',
                    'scripture_reference': 'Salmo 23',
                    'devotional_content': 'Contenido...',
                  },
                },
              ],
            },
          },
        }),
        200,
      );
    });

    final ds = ReadingPlanRemoteDataSource(client);
    final page = await ds.getReadingPlans(memberId: 5);
    expect(page.items.single, isA<ReadingPlanModel>());
    expect(page.items.single.title, 'Salmos de Paz');
    expect(page.items.single.streakDays, 3);

    final detail = await ds.getReadingPlanDetail(readingPlanId: 1, memberId: 5);
    expect(detail.days.single.scriptureReference, 'Salmo 23');
    expect(detail.completedDayIds, [10]);

    final completed = await ds.completeDay(
      readingPlanId: 1,
      dayId: 10,
      memberId: 5,
      personalNote: 'Amén',
    );
    expect(completed.isCompleted, isTrue);
    expect(completed.streakDays, 4);
  });
}
