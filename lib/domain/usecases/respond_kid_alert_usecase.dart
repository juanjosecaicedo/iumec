import 'package:injectable/injectable.dart';
import '../entities/kids/kid_checkin.dart';
import '../repositories/kids_checkin_repository.dart';

@lazySingleton
class RespondKidAlertUseCase {
  final KidsCheckinRepository _repository;
  const RespondKidAlertUseCase(this._repository);

  Future<KidAlert> call(int memberId, int alertId, {required bool onMyWay}) =>
      _repository.respondAlert(memberId, alertId, onMyWay: onMyWay);
}
