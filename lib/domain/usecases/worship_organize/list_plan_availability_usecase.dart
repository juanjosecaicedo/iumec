import 'package:injectable/injectable.dart';
import '../../entities/worship_availability.dart';
import '../../repositories/worship_organize_repository.dart';

@lazySingleton
class ListPlanAvailabilityUseCase {
  final WorshipOrganizeRepository _repository;
  const ListPlanAvailabilityUseCase(this._repository);

  Future<List<WorshipAvailability>> call(int planId) =>
      _repository.getAvailability(planId);
}
