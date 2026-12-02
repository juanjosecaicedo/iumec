import 'package:injectable/injectable.dart';

import '../../repositories/worship_organize_repository.dart';

@lazySingleton
class DeleteWorshipPositionUseCase {
  final WorshipOrganizeRepository _repository;
  const DeleteWorshipPositionUseCase(this._repository);

  Future<void> call(int id) => _repository.deletePosition(id);
}
