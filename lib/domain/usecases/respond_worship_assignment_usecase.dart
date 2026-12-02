import 'package:injectable/injectable.dart';
import '../entities/worship_assignment.dart';
import '../repositories/worship_agenda_repository.dart';

@lazySingleton
class RespondWorshipAssignmentUseCase {
  final WorshipAgendaRepository _repository;
  const RespondWorshipAssignmentUseCase(this._repository);

  Future<WorshipAssignment> call(
    int id,
    WorshipAssignmentStatus status, {
    String? declineReason,
  }) => _repository.respond(id, status, declineReason: declineReason);
}
