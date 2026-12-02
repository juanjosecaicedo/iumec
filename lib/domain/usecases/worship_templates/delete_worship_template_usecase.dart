import 'package:injectable/injectable.dart';

import '../../repositories/worship_templates_repository.dart';

@lazySingleton
class DeleteWorshipTemplateUseCase {
  final WorshipTemplatesRepository _repository;
  const DeleteWorshipTemplateUseCase(this._repository);

  Future<void> call(int id) => _repository.deleteTemplate(id);
}
