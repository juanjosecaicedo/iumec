import 'package:injectable/injectable.dart';
import '../../entities/worship_template.dart';
import '../../repositories/worship_templates_repository.dart';

@lazySingleton
class ListWorshipTemplatesUseCase {
  final WorshipTemplatesRepository _repository;
  const ListWorshipTemplatesUseCase(this._repository);

  Future<List<WorshipTemplate>> call() => _repository.getTemplates();
}
