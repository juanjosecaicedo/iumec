import 'package:injectable/injectable.dart';
import '../../entities/worship_plan_source.dart';
import '../../repositories/worship_organize_repository.dart';

@lazySingleton
class ListPlanSourcesUseCase {
  final WorshipOrganizeRepository _repository;
  const ListPlanSourcesUseCase(this._repository);

  Future<List<WorshipPlanSource>> call(DateTime from, DateTime to) =>
      _repository.getPlanSources(from, to);
}
