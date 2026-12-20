import 'package:injectable/injectable.dart';
import '../entities/kids/kid_pickup_person.dart';
import '../repositories/kids_checkin_repository.dart';

@lazySingleton
class GetKidPickupPeopleUseCase {
  final KidsCheckinRepository _repository;
  const GetKidPickupPeopleUseCase(this._repository);

  Future<List<KidPickupPerson>> call(int memberId) => _repository.getPickupPeople(memberId);
}
