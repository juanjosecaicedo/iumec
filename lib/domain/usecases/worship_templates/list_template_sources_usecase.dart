import 'package:injectable/injectable.dart';
import '../../entities/worship_plan_source.dart';
import '../../repositories/worship_templates_repository.dart';

@lazySingleton
class ListTemplateSourcesUseCase {
  final WorshipTemplatesRepository _repository;
  const ListTemplateSourcesUseCase(this._repository);

  Future<List<WorshipPlanSource>> call(DateTime from, DateTime to) =>
      _repository.getPlanSources(from, to);
}
