import 'package:injectable/injectable.dart';

import '../../repositories/worship_organize_repository.dart';

@lazySingleton
class RemoveSchedulePersonUseCase {
  final WorshipOrganizeRepository _repository;
  const RemoveSchedulePersonUseCase(this._repository);

  Future<void> call(int assignmentId) =>
      _repository.removeAssignment(assignmentId);
}
