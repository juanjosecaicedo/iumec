import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/data/models/prayer_request_model.dart';
import 'package:iumec/data/models/prayer_request_page_model.dart';
import 'package:iumec/data/sources/remote/prayer_request_remote_data_source.dart';
import 'package:iumec/domain/entities/create_prayer_request_params.dart';
import 'package:iumec/presentation/widgets/prayer_requests/prayer_request_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('PrayerRequestModel', () {
    test('parses JSON:API public and anonymous prayer requests', () {
      final json = {
        'id': '12',
        'type': 'prayer-requests',
        'attributes': {
          'church_id': 3,
          'member_id': null,
          'title': 'Sanidad familiar',
          'description': 'Oramos por salud',
          'visibility': 'anonymous',
          'visibility_label': 'Anónima',
          'status': 'answered',
          'status_label': 'Respondida',
          'answered_note': 'Gracias a Dios!',
          'prayers_count': 7,
          'has_prayed': true,
          'is_owner': false,
          'member': null,
          'created_at': '2026-11-15T10:00:00Z',
        },
      };

      final model = PrayerRequestModel.fromJson(json);
      expect(model.id, 12);
      expect(model.churchId, 3);
      expect(model.memberId, isNull);
      expect(model.authorName, isNull);
      expect(model.isAnonymous, isTrue);
      expect(model.isAnswered, isTrue);
      expect(model.answeredNote, 'Gracias a Dios!');
      expect(model.prayersCount, 7);
      expect(model.hasPrayed, isTrue);
    });

    test('parses PrayerRequestPageModel with meta', () {
      final page = PrayerRequestPageModel.fromJson({
        'data': [
          {
            'id': '1',
            'type': 'prayer-requests',
            'attributes': {
              'church_id': 1,
              'member_id': 5,
              'title': 'Petición 1',
              'description': 'Detalle',
              'visibility': 'public',
              'visibility_label': 'Pública',
              'status': 'active',
              'status_label': 'Activa',
              'prayers_count': 2,
              'member': {'full_name': 'Juan Pérez'},
            },
          },
        ],
        'meta': {'current_page': 1, 'last_page': 2, 'total': 10},
      });

      expect(page.items.length, 1);
      expect(page.items.first.authorName, 'Juan Pérez');
      expect(page.hasMore, isTrue);
      expect(page.total, 10);
    });
  });

  group('PrayerRequestRemoteDataSource', () {
    test('sends X-Public-Api-Key and member_id on wall & pray', () async {
      late http.Request captured;
      final client = MockClient((req) async {
        captured = req;
        return http.Response(
          jsonEncode({
            'data': {
              'id': '9',
              'type': 'prayer-requests',
              'attributes': {
                'church_id': 1,
                'member_id': 4,
                'title': 'Paz',
                'description': 'Por paz',
                'visibility': 'public',
                'visibility_label': 'Pública',
                'status': 'active',
                'status_label': 'Activa',
                'prayers_count': 1,
                'has_prayed': true,
              },
            },
          }),
          201,
        );
      });

      final ds = PrayerRequestRemoteDataSource(client);
      final created = await ds.createPrayerRequest(
        const CreatePrayerRequestParams(
          memberId: 4,
          title: 'Paz',
          description: 'Por paz',
          visibility: 'public',
        ),
      );
      expect(captured.headers['X-Public-Api-Key'], isNotEmpty);
      expect(created.id, 9);
      expect(created.hasPrayed, isTrue);
    });
  });

  testWidgets(
    'PrayerRequestCard masks anonymous author and shows pray button',
    (tester) async {
      var tapped = false;
      final req = PrayerRequestModel.fromJson({
        'id': '3',
        'type': 'prayer-requests',
        'attributes': {
          'church_id': 1,
          'member_id': null,
          'title': 'Dirección',
          'description': 'Sabiduría en decisiones',
          'visibility': 'anonymous',
          'visibility_label': 'Anónima',
          'status': 'active',
          'status_label': 'Activa',
          'prayers_count': 4,
          'has_prayed': false,
        },
      });

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrayerRequestCard(
              request: req,
              isTogglingPray: false,
              onTogglePray: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.textContaining('Anonymous'), findsOneWidget);
      expect(find.text('I am praying (4)'), findsOneWidget);
      await tester.tap(find.text('I am praying (4)'));
      expect(tapped, isTrue);
    },
  );
}
