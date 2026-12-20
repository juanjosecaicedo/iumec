import 'package:injectable/injectable.dart';
import '../entities/kids/kid_pickup_person.dart';
import '../repositories/kids_checkin_repository.dart';

@lazySingleton
class UpdateKidPickupPhotoUseCase {
  final KidsCheckinRepository _repository;
  const UpdateKidPickupPhotoUseCase(this._repository);

  Future<KidPickupPerson> call(int memberId, int personId, String photoPath) =>
      _repository.updatePickupPhoto(memberId, personId, photoPath);
}
