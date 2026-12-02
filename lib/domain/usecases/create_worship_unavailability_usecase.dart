import 'package:injectable/injectable.dart';
import '../entities/worship_unavailability.dart';
import '../repositories/worship_agenda_repository.dart';

@lazySingleton
class CreateWorshipUnavailabilityUseCase {
  final WorshipAgendaRepository _repository;
  const CreateWorshipUnavailabilityUseCase(this._repository);

  Future<WorshipUnavailability> call({
    required DateTime startsAt,
    required DateTime endsAt,
    String? reason,
  }) => _repository.createUnavailability(
    startsAt: startsAt,
    endsAt: endsAt,
    reason: reason,
  );
}
