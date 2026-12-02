import 'package:injectable/injectable.dart';
import '../../entities/worship_group.dart';
import '../../repositories/worship_templates_repository.dart';

@lazySingleton
class ListTemplateGroupsUseCase {
  final WorshipTemplatesRepository _repository;
  const ListTemplateGroupsUseCase(this._repository);

  Future<List<WorshipGroup>> call() => _repository.getGroups();
}
