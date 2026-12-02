import 'package:injectable/injectable.dart';
import '../entities/worship_plan_detail.dart';
import '../entities/worship_setlist_item.dart';
import '../repositories/worship_plan_repository.dart';

@lazySingleton
class SaveWorshipSetlistUseCase {
  final WorshipPlanRepository _repository;
  const SaveWorshipSetlistUseCase(this._repository);

  Future<WorshipPlanDetail> call(int planId, List<WorshipSetlistItem> items) =>
      _repository.saveSetlist(planId, items);
}
