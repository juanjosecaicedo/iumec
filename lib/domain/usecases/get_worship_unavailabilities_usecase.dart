import 'package:injectable/injectable.dart';
import '../entities/worship_unavailability.dart';
import '../repositories/worship_agenda_repository.dart';

@lazySingleton
class GetWorshipUnavailabilitiesUseCase {
  final WorshipAgendaRepository _repository;
  const GetWorshipUnavailabilitiesUseCase(this._repository);

  Future<List<WorshipUnavailability>> call() =>
      _repository.getUnavailabilities();
}
