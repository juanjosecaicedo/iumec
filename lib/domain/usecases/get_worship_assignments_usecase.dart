import 'package:injectable/injectable.dart';
import '../entities/worship_assignment.dart';
import '../repositories/worship_agenda_repository.dart';

@lazySingleton
class GetWorshipAssignmentsUseCase {
  final WorshipAgendaRepository _repository;
  const GetWorshipAssignmentsUseCase(this._repository);

  Future<List<WorshipAssignment>> call({bool past = false}) =>
      _repository.getAssignments(past: past);
}
