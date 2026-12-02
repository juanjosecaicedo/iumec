import 'package:injectable/injectable.dart';
import '../../entities/worship_template.dart';
import '../../repositories/worship_templates_repository.dart';

@lazySingleton
class SaveWorshipTemplateUseCase {
  final WorshipTemplatesRepository _repository;
  const SaveWorshipTemplateUseCase(this._repository);

  Future<WorshipTemplate> call(WorshipTemplate template) =>
      _repository.saveTemplate(template);
}
