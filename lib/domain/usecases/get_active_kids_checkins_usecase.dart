import 'package:injectable/injectable.dart';
import '../entities/kids/kid_checkin.dart';
import '../repositories/kids_checkin_repository.dart';

@lazySingleton
class GetActiveKidsCheckinsUseCase {
  final KidsCheckinRepository _repository;
  const GetActiveKidsCheckinsUseCase(this._repository);

  Future<List<KidCheckinPass>> call(int memberId) => _repository.getActive(memberId);
}
