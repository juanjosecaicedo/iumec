import 'package:injectable/injectable.dart';
import '../../entities/worship_group.dart';
import '../../repositories/worship_organize_repository.dart';

@lazySingleton
class ListWorshipGroupsUseCase {
  final WorshipOrganizeRepository _repository;
  const ListWorshipGroupsUseCase(this._repository);

  Future<List<WorshipGroup>> call() => _repository.getGroups();
}
