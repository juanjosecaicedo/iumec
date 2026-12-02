import 'package:injectable/injectable.dart';
import '../../entities/worship_position.dart';
import '../../repositories/worship_organize_repository.dart';

@lazySingleton
class ListWorshipPositionsUseCase {
  final WorshipOrganizeRepository _repository;
  const ListWorshipPositionsUseCase(this._repository);

  Future<List<WorshipPosition>> call() => _repository.getPositions();
}
