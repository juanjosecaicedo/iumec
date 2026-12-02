import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/domain/entities/worship_assignment.dart';
import 'package:iumec/domain/usecases/create_worship_unavailability_usecase.dart';
import 'package:iumec/domain/usecases/delete_worship_unavailability_usecase.dart';
import 'package:iumec/domain/usecases/get_worship_assignments_usecase.dart';
import 'package:iumec/domain/usecases/get_worship_unavailabilities_usecase.dart';
import 'package:iumec/domain/usecases/respond_worship_assignment_usecase.dart';
import 'package:iumec/presentation/providers/worship_agenda_provider.dart';
import 'package:iumec/presentation/providers/worship_unavailability_provider.dart';
import 'package:iumec/presentation/widgets/worship/agenda/decline_reason.dart';

import 'fake_agenda_repository.dart';

void main() {
  late FakeAgendaRepository repo;
  late WorshipAgendaProvider agenda;

  setUp(() {
    repo = FakeAgendaRepository()
      ..upcoming = [
        assignment(1),
        assignment(2, status: WorshipAssignmentStatus.accepted),
        assignment(3),
      ];
    agenda = WorshipAgendaProvider(
      GetWorshipAssignmentsUseCase(repo),
      RespondWorshipAssignmentUseCase(repo),
    );
  });

  test(
    'classifies pending, featured and the rest of the upcoming list',
    () async {
      await agenda.load();
      expect(agenda.pending.length, 2);
      expect(agenda.featured!.id, 1);
      expect(agenda.visible.map((a) => a.id), [2, 3]);
      await agenda.setFilter(WorshipAgendaFilter.pending);
      expect(agenda.visible.map((a) => a.id), [1, 3]);
    },
  );

  test('past keeps only services already held, newest first', () async {
    repo.past = [
      assignment(5, at: DateTime(2020, 1, 1)),
      assignment(6, at: DateTime(2021, 1, 1)),
    ];
    await agenda.setFilter(WorshipAgendaFilter.past);
    expect(agenda.visible.map((a) => a.id), [6, 5]);
  });

  test('respond sends the answer and refreshes', () async {
    await agenda.load();
    final ok = await agenda.respond(
      agenda.featured!,
      WorshipAssignmentStatus.declined,
      reason: 'Viaje',
    );
    expect(ok, isTrue);
    expect(repo.responses.single, (
      1,
      WorshipAssignmentStatus.declined,
      'Viaje',
    ));
    expect(agenda.pending.map((a) => a.id), [3]);
  });

  test('load failure leaves a message', () async {
    repo.failWith = const NetworkFailure();
    await agenda.load();
    expect(agenda.error, isNotNull);
  });

  test('silent refresh updates data without showing a loading state', () async {
    await agenda.load();
    var sawLoading = false;
    agenda.addListener(() => sawLoading = sawLoading || agenda.loading);
    repo.upcoming = [assignment(4)];

    await agenda.load(silent: true);

    expect(agenda.pending.map((a) => a.id), [4]);
    expect(agenda.loading, isFalse);
    expect(sawLoading, isFalse);
  });

  test('decline reason joins reason and note, capped at 255', () {
    expect(
      composeDeclineReason('Viaje', 'Estaré fuera'),
      'Viaje: Estaré fuera',
    );
    expect(composeDeclineReason('Salud', ''), 'Salud');
    expect(composeDeclineReason(null, ' nota '), 'nota');
    expect(composeDeclineReason('Viaje', 'x' * 400).length, 255);
  });

  test('unavailability covers whole days and can be removed', () async {
    final p = WorshipUnavailabilityProvider(
      GetWorshipUnavailabilitiesUseCase(repo),
      CreateWorshipUnavailabilityUseCase(repo),
      DeleteWorshipUnavailabilityUseCase(repo),
    );
    expect(
      await p.add(
        DateTime(2030, 5, 3, 14),
        DateTime(2030, 5, 5, 8),
        reason: ' ',
      ),
      isTrue,
    );
    expect(repo.created.single.$1, DateTime(2030, 5, 3));
    expect(repo.created.single.$2, DateTime(2030, 5, 5, 23, 59, 59));
    expect(repo.created.single.$3, isNull);
    expect(p.isUnavailable(DateTime(2030, 5, 4)), isTrue);
    await p.remove(p.items.single);
    expect(p.items, isEmpty);
  });
}
