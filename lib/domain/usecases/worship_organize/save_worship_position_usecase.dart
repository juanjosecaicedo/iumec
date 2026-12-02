import 'package:injectable/injectable.dart';
import '../../entities/worship_position.dart';
import '../../repositories/worship_organize_repository.dart';

@lazySingleton
class SaveWorshipPositionUseCase {
  final WorshipOrganizeRepository _repository;
  const SaveWorshipPositionUseCase(this._repository);

  Future<WorshipPosition> call({
    int? id,
    required String name,
    required bool leadsWorship,
    String? groupName,
  }) => _repository.savePosition(
    id: id,
    name: name,
    leadsWorship: leadsWorship,
    groupName: groupName,
  );
}
