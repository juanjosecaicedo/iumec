import 'package:iumec/domain/entities/worship_assignment.dart';
import 'package:iumec/domain/entities/worship_unavailability.dart';
import 'package:iumec/domain/repositories/worship_agenda_repository.dart';

WorshipAssignment assignment(
  int id, {
  WorshipAssignmentStatus status = WorshipAssignmentStatus.pending,
  DateTime? at,
  String title = 'Culto dominical',
  String? publishedBy = 'Pablo Ríos',
  int songsCount = 4,
}) => WorshipAssignment(
  id: id,
  planId: id + 100,
  planTitle: title,
  planStartsAt: at ?? DateTime.now().add(Duration(days: id)),
  positionName: 'Voz principal',
  leadsWorship: true,
  status: status,
  publishedBy: publishedBy,
  songsCount: songsCount,
);

class FakeAgendaRepository implements WorshipAgendaRepository {
  List<WorshipAssignment> upcoming = [];
  List<WorshipAssignment> past = [];
  List<WorshipUnavailability> unavailabilities = [];
  Object? failWith;
  final responses = <(int, WorshipAssignmentStatus, String?)>[];
  final created = <(DateTime, DateTime, String?)>[];

  @override
  Future<List<WorshipAssignment>> getAssignments({bool past = false}) async {
    if (failWith != null) throw failWith!;
    return past ? [...this.past, ...upcoming] : upcoming;
  }

  @override
  Future<WorshipAssignment> respond(
    int id,
    WorshipAssignmentStatus status, {
    String? declineReason,
  }) async {
    if (failWith != null) throw failWith!;
    responses.add((id, status, declineReason));
    final done = assignment(id, status: status);
    upcoming = [for (final a in upcoming) a.id == id ? done : a];
    return done;
  }

  @override
  Future<List<WorshipUnavailability>> getUnavailabilities() async {
    if (failWith != null) throw failWith!;
    return unavailabilities;
  }

  @override
  Future<WorshipUnavailability> createUnavailability({
    required DateTime startsAt,
    required DateTime endsAt,
    String? reason,
  }) async {
    created.add((startsAt, endsAt, reason));
    final u = WorshipUnavailability(
      id: 9,
      startsAt: startsAt,
      endsAt: endsAt,
      reason: reason,
    );
    unavailabilities = [...unavailabilities, u];
    return u;
  }

  @override
  Future<void> deleteUnavailability(int id) async =>
      unavailabilities = unavailabilities.where((u) => u.id != id).toList();
}
