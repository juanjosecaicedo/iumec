import 'package:injectable/injectable.dart';
import '../../entities/worship_organizer.dart';
import '../../repositories/worship_organize_repository.dart';

@lazySingleton
class AddWorshipOrganizerUseCase {
  final WorshipOrganizeRepository _repository;
  const AddWorshipOrganizerUseCase(this._repository);

  Future<void> call({
    required int memberId,
    required WorshipOrganizerRole role,
  }) => _repository.addOrganizer(memberId: memberId, role: role);
}
