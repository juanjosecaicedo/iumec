import 'package:injectable/injectable.dart';
import '../entities/kids/kid_child.dart';
import '../entities/kids/new_kid.dart';
import '../repositories/kids_checkin_repository.dart';

@lazySingleton
class AddKidUseCase {
  final KidsCheckinRepository _repository;
  const AddKidUseCase(this._repository);

  Future<KidsFamily> call(int memberId, NewKid kid) => _repository.addKid(memberId, kid);
}
