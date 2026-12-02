import 'package:injectable/injectable.dart';
import '../../entities/worship_group.dart';
import '../../repositories/worship_organize_repository.dart';

@lazySingleton
class AddWorshipGroupUseCase {
  final WorshipOrganizeRepository _repository;
  const AddWorshipGroupUseCase(this._repository);

  Future<WorshipGroup> call(int teamId) => _repository.addGroup(teamId);
}
