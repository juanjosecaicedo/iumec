import 'package:injectable/injectable.dart';
import '../../domain/entities/worship_assignment.dart';
import '../../domain/entities/worship_unavailability.dart';
import '../../domain/repositories/worship_agenda_repository.dart';
import '../sources/remote/worship_agenda_remote_data_source.dart';

@LazySingleton(as: WorshipAgendaRepository)
class WorshipAgendaRepositoryImpl implements WorshipAgendaRepository {
  final WorshipAgendaRemoteDataSource _remote;
  const WorshipAgendaRepositoryImpl(this._remote);

  @override
  Future<List<WorshipAssignment>> getAssignments({bool past = false}) =>
      _remote.getAssignments(past: past);

  @override
  Future<WorshipAssignment> respond(
    int assignmentId,
    WorshipAssignmentStatus status, {
    String? declineReason,
  }) => _remote.respond(assignmentId, status, declineReason: declineReason);

  @override
  Future<List<WorshipUnavailability>> getUnavailabilities() =>
      _remote.getUnavailabilities();

  @override
  Future<WorshipUnavailability> createUnavailability({
    required DateTime startsAt,
    required DateTime endsAt,
    String? reason,
  }) => _remote.createUnavailability(
    startsAt: startsAt,
    endsAt: endsAt,
    reason: reason,
  );

  @override
  Future<void> deleteUnavailability(int id) => _remote.deleteUnavailability(id);
}
