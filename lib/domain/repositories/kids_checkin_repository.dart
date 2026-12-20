import '../entities/kids/kid_checkin.dart';
import '../entities/kids/kid_child.dart';
import '../entities/kids/kid_pickup_person.dart';
import '../entities/kids/kid_service.dart';
import '../entities/kids/new_kid.dart';

abstract class KidsCheckinRepository {
  Future<KidsFamily> getFamily(int memberId);
  Future<KidsFamily> addKid(int memberId, NewKid kid);
  Future<KidsFamily> updateCare(int memberId, int childId, {String? allergies, String? medicalNotes});
  Future<KidsServices> getServices(int memberId);
  Future<KidCheckinPass> preCheckin(int memberId, int serviceId, List<int> childIds);
  Future<List<KidCheckinPass>> getActive(int memberId);
  Future<KidAlert> respondAlert(int memberId, int alertId, {required bool onMyWay});
  Future<List<KidPickupPerson>> getPickupPeople(int memberId);
  Future<KidPickupPerson> addPickupPerson(int memberId, NewKidPickupPerson person);
  Future<KidPickupPerson> updatePickupPhoto(int memberId, int personId, String photoPath);
  Future<void> removePickupPerson(int memberId, int personId);
  Uri pickupPhotoUri(int memberId, int personId);
}
