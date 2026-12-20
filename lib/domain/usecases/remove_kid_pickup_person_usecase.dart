import 'package:injectable/injectable.dart';
import '../repositories/kids_checkin_repository.dart';

@lazySingleton
class RemoveKidPickupPersonUseCase {
  final KidsCheckinRepository _repository;
  const RemoveKidPickupPersonUseCase(this._repository);

  Future<void> call(int memberId, int personId) => _repository.removePickupPerson(memberId, personId);

  Uri photoUri(int memberId, int personId) => _repository.pickupPhotoUri(memberId, personId);
}
