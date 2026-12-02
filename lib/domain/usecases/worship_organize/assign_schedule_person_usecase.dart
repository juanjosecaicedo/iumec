import 'package:injectable/injectable.dart';

import '../../repositories/worship_organize_repository.dart';

@lazySingleton
class AssignSchedulePersonUseCase {
  final WorshipOrganizeRepository _repository;
  const AssignSchedulePersonUseCase(this._repository);

  Future<void> call({
    required int planId,
    required int memberId,
    required int positionId,
    int? teamId,
    bool force = false,
  }) => _repository.assign(
    planId: planId,
    memberId: memberId,
    positionId: positionId,
    teamId: teamId,
    force: force,
  );
}
