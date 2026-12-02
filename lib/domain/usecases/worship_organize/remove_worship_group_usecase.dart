import 'package:injectable/injectable.dart';

import '../../repositories/worship_organize_repository.dart';

@lazySingleton
class RemoveWorshipGroupUseCase {
  final WorshipOrganizeRepository _repository;
  const RemoveWorshipGroupUseCase(this._repository);

  Future<void> call(int groupId) => _repository.removeGroup(groupId);
}
