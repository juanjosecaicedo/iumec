import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/domain/entities/worship_availability.dart';
import 'package:iumec/domain/entities/worship_organizer.dart';
import 'builders.dart';
import 'fake_worship_organize_repository.dart';

void main() {
  late FakeWorshipOrganizeRepository repo;
  setUp(() => repo = FakeWorshipOrganizeRepository());

  test('panel counts what is pending and the positions that lead', () async {
    final p = panelProvider(repo);
    await p.load(canSchedule: true, canSettings: true);
    expect(p.pending.length, 1);
    expect(p.nearest!.title, 'Culto');
    expect(p.drafts, 1);
    expect(p.positionsCount, 3);
    expect(p.leadingPositions, 1);
    expect(p.groupNames, ['Alabanza Domingo']);
  });

  test('scheduling provider creates a plan from a source', () async {
    final p = schedulingProvider(repo);
    await p.load();
    final plan = await p.create(p.sources.first);
    expect(plan, isNotNull);
    expect(p.sources, isEmpty);
  });

  test(
    'editor asks to confirm a conflict, then schedules with force',
    () async {
      final p = editorProvider(repo);
      await p.load(1);
      expect(
        p.availabilityFor(10)!.status,
        WorshipAvailabilityStatus.unavailable,
      );
      expect(p.availabilityFor(12)!.status, WorshipAvailabilityStatus.busy);
      expect(
        p.availabilityFor(11)!.status,
        WorshipAvailabilityStatus.available,
      );

      final first = await p.assign(memberId: 10, positionId: 2, teamId: 5);
      expect(first.ok, isFalse);
      expect(first.conflicts.single.detail, 'viaje');
      expect(p.plan!.people, isEmpty);

      final forced = await p.assign(
        memberId: 10,
        positionId: 2,
        teamId: 5,
        force: true,
      );
      expect(forced.ok, isTrue);
      expect(p.plan!.peopleIn(2).single.memberId, 10);

      expect(await p.remove(p.plan!.people.single), isTrue);
      expect(p.plan!.people, isEmpty);
      expect(await p.publish(), isTrue);
      expect(p.plan!.isDraft, isFalse);
    },
  );

  test('settings shows the 422 message of a position in use', () async {
    final p = settingsProvider(repo);
    await p.loadPositions();
    repo.failDelete = true;
    expect(await p.deletePosition(p.positions.first), isFalse);
    expect(p.actionError, 'La posición está en uso.');
    expect(
      await p.savePosition(
        name: 'Bajo',
        leadsWorship: false,
        groupName: 'Banda',
      ),
      isTrue,
    );
    expect(repo.calls, contains('save:Bajo:false:Banda'));
    expect(p.sections, ['Voz']);
  });

  test('organizers add and remove', () async {
    final p = organizersProvider(repo);
    await p.load();
    expect(p.byRole(WorshipOrganizerRole.administrativeDirector).length, 1);
    await p.add(11, WorshipOrganizerRole.scheduler);
    await p.remove(p.organizers.first);
    expect(repo.calls, ['addOrganizer:11:scheduler', 'removeOrganizer:1']);
  });
}
