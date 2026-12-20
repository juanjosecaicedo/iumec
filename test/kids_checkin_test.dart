import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:iumec/data/sources/remote/kids_checkin_remote_data_source.dart';
import 'package:iumec/data/models/kids_checkin_models.dart';
import 'package:iumec/domain/entities/kids/kid_checkin.dart';
import 'package:iumec/domain/entities/kids/kid_child.dart';
import 'package:iumec/domain/entities/kids/kid_pickup_person.dart';
import 'package:iumec/domain/entities/kids/kid_service.dart';
import 'package:iumec/domain/entities/kids/new_kid.dart';
import 'package:iumec/domain/repositories/kids_checkin_repository.dart';
import 'package:iumec/domain/usecases/add_kid_pickup_person_usecase.dart';
import 'package:iumec/domain/usecases/get_kid_pickup_people_usecase.dart';
import 'package:iumec/domain/usecases/remove_kid_pickup_person_usecase.dart';
import 'package:iumec/domain/usecases/update_kid_pickup_photo_usecase.dart';
import 'package:iumec/presentation/providers/kid_pickup_people_provider.dart';

Map<String, dynamic> _batch({String status = 'checked_in', Map<String, dynamic>? alert}) => {
      'id': '7',
      'type': 'kid-checkin-batches',
      'attributes': {
        'pickup_code': 'K7M4',
        'qr_token': 'token-123',
        'service': {'id': 1, 'name': 'Culto dominical'},
        'checkins': [
          {
            'id': '11',
            'child': {'full_name': 'Sofía Pérez'},
            'room': {'id': 2, 'name': 'Exploradores'},
            'status': status,
            'status_label': 'En salón',
            'open_alert': alert,
          },
        ],
      },
    };

void main() {
  test('family payload lists children with allergies and suggested room', () {
    final family = KidsCheckinModels.family({
      'data': {
        'family': {'id': 1, 'name': 'Familia Pérez'},
        'children': [
          {'id': 3, 'first_name': 'Sofía', 'full_name': 'Sofía Pérez', 'age_months': 66, 'allergies': 'Maní', 'suggested_room': {'id': 2, 'name': 'Exploradores'}},
        ],
      },
    });
    expect(family.name, 'Familia Pérez');
    expect(family.children.single.hasAllergies, isTrue);
    expect(family.children.single.suggestedRoom, 'Exploradores');
  });

  test('a pass exposes the code, QR and a waiting call from the teacher', () {
    final pass = KidsCheckinModels.pass(_batch(alert: {'id': 5, 'reason': 'crying', 'reason_label': 'Está llorando', 'status': 'sent'}));
    expect(pass.pickupCode, 'K7M4');
    expect(pass.qrToken, 'token-123');
    expect(pass.isActive, isTrue);
    expect(pass.waitingAlert?.reasonLabel, 'Está llorando');
  });

  test('a picked-up child leaves no active pass and no waiting call', () {
    final pass = KidsCheckinModels.pass(_batch(status: 'checked_out', alert: {'id': 5, 'status': 'sent'}));
    expect(pass.isActive, isFalse);
    expect(pass.waitingAlert, isNull);
  });

  test('the photo is uploaded from memory with its file name', () async {
    http.BaseRequest? sent;
    final client = MockClient((request) async {
      sent = request;
      return http.Response('{"data":{"id":"9","attributes":{"name":"Rosa","has_photo":true}}}', 201);
    });
    final remote = KidsCheckinRemoteDataSource(client);
    final body = await remote.upload('pickup-people', {'member_id': '1', 'name': 'Rosa'},
        KidPhoto(bytes: Uint8List.fromList([1, 2, 3]), name: 'camera.jpg'));

    expect(KidsCheckinModels.person(body['data'] as Map<String, dynamic>).hasPhoto, isTrue);
    expect(sent!.headers['content-type'], startsWith('multipart/form-data'));
    expect(sent!.contentLength, greaterThan(0));
  });

  test('removing a person rolls back when the API refuses', () async {
    final repo = _FakeRepository();
    final provider = KidPickupPeopleProvider(GetKidPickupPeopleUseCase(repo), AddKidPickupPersonUseCase(repo),
        UpdateKidPickupPhotoUseCase(repo), RemoveKidPickupPersonUseCase(repo));
    await provider.load(1);
    expect(provider.people, hasLength(2));

    repo.failRemove = true;
    await expectLater(provider.remove(1, 2), throwsException);
    expect(provider.people, hasLength(2));

    repo.failRemove = false;
    await provider.remove(1, 2);
    expect(provider.people.map((p) => p.name), ['Ana']);
  });
}

class _FakeRepository implements KidsCheckinRepository {
  bool failRemove = false;

  @override
  Future<List<KidPickupPerson>> getPickupPeople(int memberId) async => const [
        KidPickupPerson(id: 1, name: 'Ana', isGuardian: true),
        KidPickupPerson(id: 2, name: 'Abuela Rosa', hasPhoto: true),
      ];

  @override
  Future<void> removePickupPerson(int memberId, int personId) async {
    if (failRemove) throw Exception('refused');
  }

  @override
  Uri pickupPhotoUri(int memberId, int personId) => Uri.parse('https://example.test/photo/$personId');

  @override
  Future<KidPickupPerson> addPickupPerson(int memberId, NewKidPickupPerson person) => throw UnimplementedError();
  @override
  Future<KidPickupPerson> updatePickupPhoto(int memberId, int personId, KidPhoto photo) => throw UnimplementedError();
  @override
  Future<KidsFamily> getFamily(int memberId) => throw UnimplementedError();
  @override
  Future<KidsFamily> addKid(int memberId, NewKid kid) => throw UnimplementedError();
  @override
  Future<KidsFamily> updateCare(int memberId, int childId, {String? allergies, String? medicalNotes}) =>
      throw UnimplementedError();
  @override
  Future<KidsServices> getServices(int memberId) => throw UnimplementedError();
  @override
  Future<KidCheckinPass> preCheckin(int memberId, int serviceId, List<int> childIds) => throw UnimplementedError();
  @override
  Future<List<KidCheckinPass>> getActive(int memberId) => throw UnimplementedError();
  @override
  Future<KidAlert> respondAlert(int memberId, int alertId, {required bool onMyWay}) => throw UnimplementedError();
}
