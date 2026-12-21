import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/data/models/prayer_request_model.dart';
import 'package:iumec/data/models/prayer_wall_models.dart';
import 'package:iumec/data/sources/remote/prayer_request_remote_data_source.dart';
import 'package:iumec/data/sources/remote/prayer_wall_remote_data_source.dart';
import 'package:iumec/domain/entities/create_prayer_request_params.dart';
import 'package:iumec/domain/entities/pray_queue.dart';
import 'package:iumec/domain/entities/prayer_encouragement.dart';
import 'package:iumec/domain/entities/prayer_request.dart';
import 'package:iumec/domain/entities/prayer_request_page.dart';
import 'package:iumec/domain/entities/prayer_request_update.dart';
import 'package:iumec/domain/entities/prayer_wall_settings.dart';
import 'package:iumec/domain/repositories/prayer_request_repository.dart';
import 'package:iumec/domain/repositories/prayer_wall_repository.dart';
import 'package:iumec/domain/usecases/get_pray_queue_usecase.dart';
import 'package:iumec/domain/usecases/toggle_pray_usecase.dart';
import 'package:iumec/presentation/providers/pray_now_provider.dart';

Map<String, dynamic> _request(int id, {bool urgent = false}) => {
      'id': '$id',
      'type': 'prayer-requests',
      'attributes': {
        'church_id': 1,
        'title': 'Petición $id',
        'description': 'Detalle',
        'visibility': 'public',
        'status': 'active',
        'category': 'health',
        'category_label': 'Salud',
        'is_urgent': urgent,
        'needs_renewal': true,
        'encouragements_count': 5,
        'updates_count': 1,
        'latest_update': {'id': 1, 'body': 'Ya lo ingresaron', 'created_at': '2026-12-19T10:00:00Z'},
      },
    };

void main() {
  test('PrayerRequestModel reads the wall v2 fields', () {
    final model = PrayerRequestModel.fromJson(_request(4, urgent: true));
    expect(model.category, 'health');
    expect(model.categoryLabel, 'Salud');
    expect(model.isUrgent, isTrue);
    expect(model.needsRenewal, isTrue);
    expect(model.encouragementsCount, 5);
    expect(model.latestUpdateBody, 'Ya lo ingresaron');
  });

  test('settings and pray queue models parse the API payloads', () {
    final settings = PrayerWallSettingsModel.fromJson({
      'data': {
        'categories': [
          {'value': 'health', 'label': 'Salud'},
        ],
        'encouragements_enabled': true,
        'encouragement_max_length': 140,
      },
    });
    expect(settings.categories.single.label, 'Salud');
    expect(settings.encouragementMaxLength, 140);
    expect(settings.crossChurch, isFalse);
    expect(
      PrayerWallSettingsModel.fromJson({'data': {'cross_church': true}}).crossChurch,
      isTrue,
    );

    final queue = PrayQueueModel.fromJson({
      'data': [_request(1, urgent: true), _request(2)],
      'meta': {'total': 12, 'urgent': 2},
    });
    expect(queue.items.length, 2);
    expect(queue.total, 12);
    expect(queue.urgent, 2);
  });

  test('a new request sends its category and urgency', () async {
    late Map<String, dynamic> sent;
    final client = MockClient((req) async {
      sent = jsonDecode(req.body) as Map<String, dynamic>;
      return http.Response(jsonEncode({'data': _request(9)}), 201);
    });
    await PrayerRequestRemoteDataSource(client).createPrayerRequest(const CreatePrayerRequestParams(
      memberId: 3,
      title: 'Cirugía',
      description: 'Oren',
      category: 'health',
      isUrgent: true,
    ));
    expect(sent['category'], 'health');
    expect(sent['is_urgent'], isTrue);
  });

  test('encouragements are posted and validation errors surface', () async {
    var calls = 0;
    final client = MockClient((req) async {
      calls++;
      expect(req.url.path, endsWith('/prayer-requests/7/encouragements'));
      if (calls == 1) {
        return http.Response(
          jsonEncode({
            'data': {
              'id': '1',
              'attributes': {'body': 'Dios es fiel', 'status': 'published', 'member': {'full_name': 'Ana'}},
            },
          }),
          201,
        );
      }
      return http.Response(jsonEncode({'message': 'Muy largo', 'errors': {'body': ['Muy largo']}}), 422);
    });
    final source = PrayerWallRemoteDataSource(client);

    final created = await source.postEncouragement(7, 3, 'Dios es fiel');
    expect(created.authorName, 'Ana');
    expect(created.isPending, isFalse);
    expect(() => source.postEncouragement(7, 3, 'x' * 600), throwsA(isA<ValidationFailure>()));
  });

  test('a pray now session prays, skips and starts again with the skipped', () async {
    final requests = _FakeRequests();
    final session = PrayNowProvider(GetPrayQueueUseCase(_FakeWall()), TogglePrayUseCase(requests));

    await session.start(3);
    expect(session.current?.id, 1);

    await session.prayCurrent(3);
    session.skipCurrent();
    expect(session.finished, isTrue);
    expect(session.prayed, 1);
    expect(session.urgentPrayed, 1);
    expect(session.skipped, 1);
    expect(requests.prayedIds, [1]);

    session.restartWithSkipped();
    expect(session.current?.id, 2);
  });
}

class _FakeWall implements PrayerWallRepository {
  @override
  Future<PrayQueue> getQueue(int memberId, {int limit = 20}) async => PrayQueueModel.fromJson({
        'data': [_request(1, urgent: true), _request(2)],
        'meta': {'total': 2, 'urgent': 1},
      });

  @override
  Future<PrayerWallSettings> getSettings(int memberId) async => const PrayerWallSettings();
  @override
  Future<List<PrayerRequestUpdate>> getUpdates(int id, int memberId) async => const [];
  @override
  Future<List<PrayerEncouragement>> getEncouragements(int id, int memberId) async => const [];
  @override
  Future<PrayerRequestUpdate> postUpdate(int id, int memberId, String body) => throw UnimplementedError();
  @override
  Future<PrayerEncouragement> postEncouragement(int id, int memberId, String body) => throw UnimplementedError();
  @override
  Future<PrayerRequest> renew(int id, int memberId) => throw UnimplementedError();
  @override
  Future<PrayerRequest> archive(int id, int memberId) => throw UnimplementedError();
}

class _FakeRequests implements PrayerRequestRepository {
  final prayedIds = <int>[];

  @override
  Future<PrayerRequest> togglePray({required int id, required int memberId}) async {
    prayedIds.add(id);
    return PrayerRequestModel.fromJson(_request(id));
  }

  @override
  Future<PrayerRequestPage> getPrayerRequests({
    required int memberId,
    bool mine = false,
    String? status,
    String? search,
    String? category,
    int page = 1,
    int perPage = 15,
  }) =>
      throw UnimplementedError();

  @override
  Future<PrayerRequest> createPrayerRequest(CreatePrayerRequestParams params) => throw UnimplementedError();

  @override
  Future<PrayerRequest> markAnswered({
    required int id,
    required int memberId,
    String? answeredNote,
    bool shareAsTestimony = false,
    bool testimonyAnonymous = false,
  }) =>
      throw UnimplementedError();
}
