import 'package:injectable/injectable.dart';

import '../repositories/worship_agenda_repository.dart';

@lazySingleton
class DeleteWorshipUnavailabilityUseCase {
  final WorshipAgendaRepository _repository;
  const DeleteWorshipUnavailabilityUseCase(this._repository);

  Future<void> call(int id) => _repository.deleteUnavailability(id);
}
