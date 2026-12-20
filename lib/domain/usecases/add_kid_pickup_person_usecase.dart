import 'package:injectable/injectable.dart';
import '../entities/kids/kid_pickup_person.dart';
import '../repositories/kids_checkin_repository.dart';

@lazySingleton
class AddKidPickupPersonUseCase {
  final KidsCheckinRepository _repository;
  const AddKidPickupPersonUseCase(this._repository);

  Future<KidPickupPerson> call(int memberId, NewKidPickupPerson person) =>
      _repository.addPickupPerson(memberId, person);
}
