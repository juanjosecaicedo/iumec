import 'package:injectable/injectable.dart';
import '../../entities/worship_plan_source.dart';
import '../../entities/worship_template_plan_result.dart';
import '../../repositories/worship_templates_repository.dart';

@lazySingleton
class CreatePlanFromTemplateUseCase {
  final WorshipTemplatesRepository _repository;
  const CreatePlanFromTemplateUseCase(this._repository);

  Future<WorshipTemplatePlanResult> call(
    int templateId,
    WorshipPlanSource source,
  ) => _repository.createPlan(templateId, source);
}
