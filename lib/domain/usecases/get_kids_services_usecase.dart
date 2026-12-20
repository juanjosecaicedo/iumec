import 'package:injectable/injectable.dart';
import '../entities/kids/kid_service.dart';
import '../repositories/kids_checkin_repository.dart';

@lazySingleton
class GetKidsServicesUseCase {
  final KidsCheckinRepository _repository;
  const GetKidsServicesUseCase(this._repository);

  Future<KidsServices> call(int memberId) => _repository.getServices(memberId);
}
