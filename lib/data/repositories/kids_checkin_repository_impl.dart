import 'package:injectable/injectable.dart';
import '../../domain/entities/kids/kid_checkin.dart';
import '../../domain/entities/kids/kid_child.dart';
import '../../domain/entities/kids/kid_pickup_person.dart';
import '../../domain/entities/kids/kid_service.dart';
import '../../domain/entities/kids/new_kid.dart';
import '../../domain/repositories/kids_checkin_repository.dart';
import '../models/kids_checkin_models.dart';
import '../sources/remote/kids_checkin_remote_data_source.dart';

@LazySingleton(as: KidsCheckinRepository)
class KidsCheckinRepositoryImpl implements KidsCheckinRepository {
  final KidsCheckinRemoteDataSource _remote;
  const KidsCheckinRepositoryImpl(this._remote);

  @override
  Future<KidsFamily> getFamily(int memberId) async => KidsCheckinModels.family(await _remote.family(memberId));

  @override
  Future<KidsFamily> addKid(int memberId, NewKid kid) async => KidsCheckinModels.family(await _remote.addKid(memberId, kid));

  @override
  Future<KidsFamily> updateCare(int memberId, int childId, {String? allergies, String? medicalNotes}) async =>
      KidsCheckinModels.family(await _remote.updateCare(memberId, childId, allergies, medicalNotes));

  @override
  Future<KidsServices> getServices(int memberId) async => KidsCheckinModels.services(await _remote.services(memberId));

  @override
  Future<KidCheckinPass> preCheckin(int memberId, int serviceId, List<int> childIds) async {
    final body = await _remote.preCheckin(memberId, serviceId, childIds);
    return KidsCheckinModels.pass(body['data'] as Map<String, dynamic>);
  }

  @override
  Future<List<KidCheckinPass>> getActive(int memberId) async => KidsCheckinModels.passes(await _remote.active(memberId));

  @override
  Future<KidAlert> respondAlert(int memberId, int alertId, {required bool onMyWay}) async {
    final body = await _remote.respondAlert(memberId, alertId, onMyWay);
    return KidsCheckinModels.alert(body['data'] as Map<String, dynamic>);
  }

  @override
  Future<List<KidPickupPerson>> getPickupPeople(int memberId) async =>
      KidsCheckinModels.people(await _remote.pickupPeople(memberId));

  @override
  Future<KidPickupPerson> addPickupPerson(int memberId, NewKidPickupPerson person) async {
    final body = await _remote.upload('pickup-people', {
      'member_id': '$memberId',
      'name': person.name,
      if (person.relationship != null) 'relationship': person.relationship!,
      if (person.documentLast4 != null) 'document_last4': person.documentLast4!,
      if (person.expiresAt != null) 'expires_at': person.expiresAt!.toIso8601String().substring(0, 10),
    }, person.photoPath);
    return KidsCheckinModels.person(body['data'] as Map<String, dynamic>);
  }

  @override
  Future<KidPickupPerson> updatePickupPhoto(int memberId, int personId, String photoPath) async {
    final body = await _remote.upload('pickup-people/$personId/photo', {'member_id': '$memberId'}, photoPath);
    return KidsCheckinModels.person(body['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> removePickupPerson(int memberId, int personId) => _remote.removePickupPerson(memberId, personId);

  @override
  Uri pickupPhotoUri(int memberId, int personId) => _remote.photoUri(memberId, personId);
}
