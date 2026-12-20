import 'package:injectable/injectable.dart';
import '../entities/kids/kid_checkin.dart';
import '../repositories/kids_checkin_repository.dart';

@lazySingleton
class PreCheckinKidsUseCase {
  final KidsCheckinRepository _repository;
  const PreCheckinKidsUseCase(this._repository);

  Future<KidCheckinPass> call(int memberId, int serviceId, List<int> childIds) =>
      _repository.preCheckin(memberId, serviceId, childIds);
}
