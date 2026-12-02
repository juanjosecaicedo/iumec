import 'package:injectable/injectable.dart';

import '../../repositories/worship_organize_repository.dart';

@lazySingleton
class RemoveWorshipOrganizerUseCase {
  final WorshipOrganizeRepository _repository;
  const RemoveWorshipOrganizerUseCase(this._repository);

  Future<void> call(int id) => _repository.removeOrganizer(id);
}
