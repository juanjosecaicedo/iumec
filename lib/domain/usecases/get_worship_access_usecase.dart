import 'package:injectable/injectable.dart';
import '../entities/worship_ability.dart';
import '../repositories/worship_access_repository.dart';

@lazySingleton
class GetWorshipAccessUseCase {
  final WorshipAccessRepository _repository;
  const GetWorshipAccessUseCase(this._repository);

  Future<WorshipAccessInfo> call() => _repository.getAccess();
}
