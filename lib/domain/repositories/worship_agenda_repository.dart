import '../entities/worship_assignment.dart';
import '../entities/worship_unavailability.dart';

abstract class WorshipAgendaRepository {
  /// All my assignments; [past] also includes services already held.
  Future<List<WorshipAssignment>> getAssignments({bool past = false});

  Future<WorshipAssignment> respond(
    int assignmentId,
    WorshipAssignmentStatus status, {
    String? declineReason,
  });

  Future<List<WorshipUnavailability>> getUnavailabilities();

  Future<WorshipUnavailability> createUnavailability({
    required DateTime startsAt,
    required DateTime endsAt,
    String? reason,
  });

  Future<void> deleteUnavailability(int id);
}
