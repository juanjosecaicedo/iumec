import 'package:injectable/injectable.dart';
import '../../entities/worship_position.dart';
import '../../repositories/worship_templates_repository.dart';

@lazySingleton
class ListTemplatePositionsUseCase {
  final WorshipTemplatesRepository _repository;
  const ListTemplatePositionsUseCase(this._repository);

  Future<List<WorshipPosition>> call() => _repository.getPositions();
}
