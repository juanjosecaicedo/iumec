import 'package:injectable/injectable.dart';
import '../entities/church.dart';
import '../repositories/church_repository.dart';

@lazySingleton
class GetChurchesUseCase {
  final ChurchRepository _repository;
  const GetChurchesUseCase(this._repository);

  Future<List<Church>> call() => _repository.getChurches();
}
