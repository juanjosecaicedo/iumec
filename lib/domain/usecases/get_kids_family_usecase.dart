import 'package:injectable/injectable.dart';
import '../entities/kids/kid_child.dart';
import '../repositories/kids_checkin_repository.dart';

@lazySingleton
class GetKidsFamilyUseCase {
  final KidsCheckinRepository _repository;
  const GetKidsFamilyUseCase(this._repository);

  Future<KidsFamily> call(int memberId) => _repository.getFamily(memberId);
}
