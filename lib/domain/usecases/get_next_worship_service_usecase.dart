import 'package:injectable/injectable.dart';
import '../entities/worship_assignment.dart';
import '../repositories/worship_agenda_repository.dart';

/// The member's nearest upcoming service that was not declined, if any.
@lazySingleton
class GetNextWorshipServiceUseCase {
  final WorshipAgendaRepository _repository;
  const GetNextWorshipServiceUseCase(this._repository);

  Future<WorshipAssignment?> call() async {
    final now = DateTime.now();
    final future =
        (await _repository.getAssignments())
            .where(
              (a) =>
                  a.status != WorshipAssignmentStatus.declined &&
                  a.planStartsAt.isAfter(now),
            )
            .toList()
          ..sort((a, b) => a.planStartsAt.compareTo(b.planStartsAt));
    return future.isEmpty ? null : future.first;
  }
}
