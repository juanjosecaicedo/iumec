import 'package:injectable/injectable.dart';
import '../../entities/worship_group.dart';
import '../../repositories/worship_organize_repository.dart';

@lazySingleton
class ListAvailableTeamsUseCase {
  final WorshipOrganizeRepository _repository;
  const ListAvailableTeamsUseCase(this._repository);

  Future<List<WorshipAvailableTeam>> call() => _repository.getAvailableTeams();
}
