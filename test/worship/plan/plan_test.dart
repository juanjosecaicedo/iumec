import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iumec/core/errors/failures.dart';
import 'package:iumec/domain/entities/member_profile.dart';
import 'package:iumec/domain/entities/worship_ability.dart';
import 'package:iumec/presentation/providers/member_session_provider.dart';
import 'package:iumec/presentation/providers/worship_access_provider.dart';
import 'package:iumec/presentation/widgets/worship/common/worship_key_chip.dart';
import 'package:iumec/presentation/widgets/worship/plan/plan_team_groups.dart';
import 'package:provider/provider.dart';
import 'package:iumec/data/models/worship_plan_detail_model.dart';
import 'package:iumec/domain/entities/worship_plan_detail.dart';
import 'package:iumec/domain/entities/worship_setlist_item.dart';
import 'package:iumec/domain/entities/worship_song_option.dart';
import 'package:iumec/domain/repositories/worship_plan_repository.dart';
import 'package:iumec/domain/usecases/delete_worship_plan_usecase.dart';
import 'package:iumec/domain/usecases/get_worship_plan_usecase.dart';
import 'package:iumec/domain/usecases/publish_worship_plan_usecase.dart';
import 'package:iumec/domain/usecases/save_worship_setlist_usecase.dart';
import 'package:iumec/domain/usecases/search_worship_songs_usecase.dart';
import 'package:iumec/presentation/providers/worship_plan_provider.dart';
import 'package:iumec/presentation/providers/worship_setlist_editor_provider.dart';
import 'package:iumec/presentation/screens/worship/worship_plan_detail_screen.dart';
import 'package:iumec/presentation/screens/worship/worship_setlist_edit_screen.dart';

const _json = {
  'data': {
    'id': '5',
    'type': 'worship_plans',
    'attributes': {
      'title': 'Culto dominical',
      'starts_at': '2026-12-06 10:00:00',
      'ends_at': '2026-12-06 12:00:00',
      'status': 'published',
      'can_edit_setlist': true,
      'assignments': [
        {
          'id': 1,
          'member_id': 10,
          'full_name': 'Sara Martínez',
          'position_name': 'Voz principal',
          'leads_worship': true,
          'status': 'accepted',
          'decline_reason': null,
        },
        {
          'id': 2,
          'member_id': 11,
          'full_name': 'Lucía Pardo',
          'position_name': 'Coros',
          'leads_worship': false,
          'status': 'declined',
          'decline_reason': 'Estaré de viaje',
        },
        {
          'id': 3,
          'member_id': 12,
          'full_name': 'Beto Rojas',
          'position_name': 'Coros',
          'leads_worship': false,
          'status': 'pending',
          'decline_reason': null,
        },
      ],
      'setlist': [
        {
          'id': 1,
          'position': 1,
          'type': 'moment',
          'title': 'Oración',
          'description': null,
          'song_id': null,
          'artist': null,
          'key': null,
          'duration_minutes': 3,
          'lead_member_id': null,
          'lead_name': null,
        },
        {
          'id': 2,
          'position': 2,
          'type': 'song',
          'title': 'Sublime gracia',
          'description': null,
          'song_id': 7,
          'artist': 'Newton',
          'key': 'G',
          'duration_minutes': 5,
          'lead_member_id': 10,
          'lead_name': 'Sara Martínez',
        },
      ],
    },
  },
};

class _FakeRepo implements WorshipPlanRepository {
  List<WorshipSetlistItem>? saved;
  Failure? failure;
  final calls = <String>[];
  Map<String, dynamic>? json;
  Failure? actionFailure;

  @override
  Future<void> publishPlan(int planId) async {
    if (actionFailure != null) throw actionFailure!;
    calls.add('publish $planId');
  }

  @override
  Future<void> deletePlan(int planId) async {
    if (actionFailure != null) throw actionFailure!;
    calls.add('delete $planId');
  }

  @override
  Future<WorshipPlanDetail> getPlan(int planId) async =>
      planDetailFromJson(json ?? _json);
  @override
  Future<WorshipPlanDetail> saveSetlist(
    int planId,
    List<WorshipSetlistItem> items,
  ) async {
    if (failure != null) throw failure!;
    saved = items;
    return planDetailFromJson(_json);
  }

  @override
  Future<List<WorshipSongOption>> searchSongs(String query) async => [
    const WorshipSongOption(id: 9, title: 'Santo', defaultKey: 'E'),
  ];
}

WorshipPlanProvider _provider(_FakeRepo r) => WorshipPlanProvider(
  GetWorshipPlanUseCase(r),
  PublishWorshipPlanUseCase(r),
  DeleteWorshipPlanUseCase(r),
);

WorshipSetlistEditorProvider _editor(_FakeRepo r) =>
    WorshipSetlistEditorProvider(
      SaveWorshipSetlistUseCase(r),
      SearchWorshipSongsUseCase(r),
    );

void main() {
  test('parses the plan, team counts and setlist', () {
    final plan = planDetailFromJson(_json);
    expect(plan.title, 'Culto dominical');
    expect(plan.isPublished, isTrue);
    expect(plan.confirmedCount, 1);
    expect(plan.pendingCount, 1);
    expect(plan.declinedCount, 1);
    expect(plan.assignments[1].declineReason, 'Estaré de viaje');
    expect(plan.totalMinutes, 8);
    expect(plan.setlist[1].songId, 7);
    expect(plan.canEditSetlist, isTrue);
  });

  test('provider loads the plan and reports failures', () async {
    final repo = _FakeRepo();
    final provider = _provider(repo);
    await provider.load(5);
    expect(provider.plan?.id, 5);
    expect(provider.error, isNull);
  });

  test('editor reorders, builds the request and keeps field errors', () async {
    final repo = _FakeRepo();
    final editor = _editor(repo)..start(planDetailFromJson(_json));
    editor.reorder(0, 1);
    expect(editor.items.first.title, 'Sublime gracia');
    editor.addMoment('Anuncios', minutes: 5);
    editor.setKey(0, 'A');
    expect(editor.leadChoices.map((a) => a.memberId), [10, 12]);
    await editor.save();
    expect(repo.saved!.map((i) => i.toRequestJson()['type']), [
      'song',
      'moment',
      'moment',
    ]);
    expect(repo.saved!.first.toRequestJson()['key'], 'A');
    expect(repo.saved!.last.toRequestJson()['title'], 'Anuncios');

    repo.failure = const ValidationFailure(
      'x',
      fieldErrors: {
        'items.0.key': ['Modo distinto'],
      },
    );
    expect(await editor.save(), isNull);
    expect(editor.errorFor(0), 'Modo distinto');
    expect(editor.errorFor(1), isNull);
  });

  testWidgets('detail screen shows team, setlist and edit button', (
    tester,
  ) async {
    final provider = _provider(_FakeRepo());
    await tester.pumpWidget(
      MaterialApp(home: WorshipPlanDetailScreen(planId: 5, provider: provider)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Culto dominical'), findsOneWidget);
    expect(find.text('1 of 3 confirmed'), findsOneWidget);
    expect(find.text('Sara Martínez'), findsOneWidget);
    expect(find.textContaining('Estaré de viaje'), findsOneWidget);
    await tester.tap(find.text('Setlist · 2'));
    await tester.pumpAndSettle();
    expect(find.text('Sublime gracia'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
  });

  testWidgets('edit screen lists items and saves', (tester) async {
    final repo = _FakeRepo();
    final editor = _editor(repo)..start(planDetailFromJson(_json));
    await tester.pumpWidget(
      MaterialApp(home: WorshipSetlistEditScreen(editor: editor)),
    );
    expect(find.textContaining('Sublime gracia'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repo.saved, hasLength(2));
  });

  group('round 2', () {
    test('parses group_name, key_overridden, tempo and time signature', () {
      final plan = planDetailFromJson(_json2());
      expect(plan.assignments.map((a) => a.groupName), [
        'Voz',
        'Banda',
        'Voz',
        null,
      ]);
      final song = plan.setlist[1];
      expect(song.keyOverridden, isTrue);
      expect(song.tempo, 72);
      expect(song.timeSignature, '4/4');
      expect(plan.setlist[0].keyOverridden, isFalse);
      expect(plan.hasOverriddenKey, isTrue);
      expect(plan.isLedBy(10), isTrue);
      expect(plan.isLedBy(11), isFalse);
    });

    test('a declined leader does not count as leading', () {
      final json = _json2();
      final a = json['data']['attributes']['assignments'] as List;
      a[2]['status'] = 'declined';
      expect(planDetailFromJson(json).isLedBy(10), isFalse);
    });

    test('groups the team: sections first, Otros last, leaders first', () {
      final groups = groupPlanTeam(planDetailFromJson(_json2()).assignments);
      expect(groups.map((e) => e.key), ['Voz', 'Banda', null]);
      expect(groups[0].value.map((a) => a.fullName), [
        'Sara Martínez',
        'Beto Rojas',
      ]);
    });

    test(
      'provider publishes (and reloads), deletes and reports failures',
      () async {
        final repo = _FakeRepo();
        final provider = _provider(repo);
        await provider.load(5);
        expect(await provider.publish(5), isTrue);
        expect(repo.calls, ['publish 5']);
        expect(provider.plan?.id, 5);
        expect(await provider.delete(5), isTrue);
        expect(repo.calls.last, 'delete 5');
        repo.actionFailure = const NetworkFailure();
        expect(await provider.delete(5), isFalse);
        expect(provider.actionError, isNotNull);
        expect(provider.acting, isFalse);
      },
    );

    test('editor edits a moment and sends who takes it', () async {
      final repo = _FakeRepo();
      final editor = _editor(repo)..start(planDetailFromJson(_json2()));
      editor.saveMoment(
        0,
        ' Oración ',
        description: 'Breve',
        minutes: 4,
        leadMemberId: 11,
      );
      expect(editor.items.length, 3);
      expect(editor.items[0].leadName, 'Beto Rojas');
      editor.saveMoment(0, 'Oración', leadMemberId: 99);
      expect(editor.items[0].leadMemberId, isNull);
      editor.saveMoment(0, 'Oración', minutes: 4, leadMemberId: 11);
      await editor.save();
      final json = repo.saved![0].toRequestJson();
      expect(json['title'], 'Oración');
      expect(json['lead_member_id'], 11);
      expect(json['duration_minutes'], 4);
    });

    testWidgets('team tab shows section headings and rows', (tester) async {
      await _pumpDetail(tester, canSchedule: false);
      expect(find.text('VOZ'), findsOneWidget);
      expect(find.text('BANDA'), findsOneWidget);
      expect(find.text('OTHERS'), findsOneWidget);
      expect(find.text('Voz principal · Leads'), findsOneWidget);
      expect(find.text('Coros · «Estaré de viaje»'), findsOneWidget);
      expect(find.byTooltip('More options'), findsNothing);
    });

    testWidgets('menu for schedulers: schedule, publish (draft) and delete', (
      tester,
    ) async {
      await _pumpDetail(tester, canSchedule: true, status: 'draft');
      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      expect(find.text('Schedule people'), findsOneWidget);
      expect(find.text('Publish'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      await tester.tap(find.text('Publish'));
      await tester.pumpAndSettle();
      expect(find.text('Publish this schedule?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(_lastRepo.calls, isEmpty);
      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Publish'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Publish'),
        ),
      );
      await tester.pumpAndSettle();
      expect(_lastRepo.calls, ['publish 5']);
    });

    testWidgets('published plans have no publish entry; delete pops', (
      tester,
    ) async {
      await _pumpDetail(tester, canSchedule: true);
      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      expect(find.text('Publish'), findsNothing);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Delete this schedule?'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Delete'),
        ),
      );
      await tester.pumpAndSettle();
      expect(_lastRepo.calls, ['delete 5']);
      expect(find.byType(WorshipPlanDetailScreen), findsNothing);
    });

    testWidgets('setlist tab: subtitles, key chip, summary, note and pencil', (
      tester,
    ) async {
      await _pumpDetail(tester, canSchedule: false, memberId: 10);
      await tester.tap(find.text('Setlist · 3'));
      await tester.pumpAndSettle();
      expect(find.text('Moment · 3 min · Mario Gil'), findsOneWidget);
      expect(find.text('Sings Sara Martínez · 72 bpm · 4/4'), findsOneWidget);
      expect(find.text('Santo, santo'), findsOneWidget);
      expect(find.text('60 bpm'), findsOneWidget);
      expect(find.text('Moment · 5 min'), findsNothing);
      expect(find.text('8 min in total · You lead'), findsOneWidget);
      expect(find.textContaining('The green key was changed'), findsOneWidget);
      expect(find.byTooltip('Edit moment'), findsNWidgets(1));
      final chip = tester.widget<WorshipKeyChip>(
        find.byType(WorshipKeyChip).first,
      );
      expect(chip.highlighted, isTrue);
    });

    testWidgets('no key note and no "you lead" without the facts', (
      tester,
    ) async {
      await _pumpDetail(
        tester,
        canSchedule: false,
        memberId: 11,
        overridden: false,
      );
      await tester.tap(find.text('Setlist · 3'));
      await tester.pumpAndSettle();
      expect(find.textContaining('The green key'), findsNothing);
      expect(find.text('8 min in total'), findsOneWidget);
    });

    testWidgets('editing a moment opens the pre-filled sheet and saves', (
      tester,
    ) async {
      final repo = _FakeRepo();
      final editor = _editor(repo)..start(planDetailFromJson(_json2()));
      await tester.pumpWidget(
        MaterialApp(home: WorshipSetlistEditScreen(editor: editor)),
      );
      await tester.tap(find.byTooltip('Edit moment').first);
      await tester.pumpAndSettle();
      expect(find.text('Edit moment'), findsWidgets);
      expect(find.widgetWithText(TextField, 'Oración'), findsOneWidget);
      expect(find.text('Who takes it'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'Oración'),
        'Apertura',
      );
      await tester.tap(find.text('Save').last);
      await tester.pumpAndSettle();
      expect(editor.items.first.title, 'Apertura');
      expect(editor.items.length, 3);
    });
  });
}

late _FakeRepo _lastRepo;

Map<String, dynamic> _json2({
  String status = 'published',
  bool overridden = true,
}) {
  Map<String, dynamic> a(
    int id,
    int m,
    String n,
    String pos,
    String? g, {
    bool leads = false,
    String st = 'accepted',
    String? why,
  }) => {
    'id': id,
    'member_id': m,
    'full_name': n,
    'position_name': pos,
    'group_name': g,
    'leads_worship': leads,
    'status': st,
    'decline_reason': why,
  };
  return {
    'data': {
      'id': '5',
      'type': 'worship_plans',
      'attributes': {
        'title': 'Culto dominical',
        'starts_at': '2026-12-06 10:00:00',
        'status': status,
        'can_edit_setlist': true,
        'assignments': [
          a(1, 11, 'Beto Rojas', 'Coros', 'Voz'),
          a(2, 13, 'Mario Gil', 'Teclado', 'Banda'),
          a(3, 10, 'Sara Martínez', 'Voz principal', 'Voz', leads: true),
          a(
            4,
            14,
            'Lucía Pardo',
            'Coros',
            null,
            st: 'declined',
            why: 'Estaré de viaje',
          ),
        ],
        'setlist': [
          {
            'id': 1,
            'type': 'moment',
            'title': 'Oración',
            'duration_minutes': 3,
            'lead_member_id': 13,
            'lead_name': 'Mario Gil',
          },
          {
            'id': 2,
            'type': 'song',
            'title': 'Cuán grande es Él',
            'song_id': 7,
            'key': 'D',
            'key_overridden': overridden,
            'default_key': 'C',
            'tempo': 72,
            'time_signature': '4/4',
            'duration_minutes': 5,
            'lead_member_id': 10,
            'lead_name': 'Sara Martínez',
          },
          {
            'id': 3,
            'type': 'song',
            'title': 'Santo, santo',
            'song_id': 8,
            'key': 'E',
            'key_overridden': false,
            'tempo': 60,
          },
        ],
      },
    },
  };
}

class _Gate extends ChangeNotifier implements WorshipAccessProvider {
  final bool schedule;
  _Gate(this.schedule);
  @override
  bool can(WorshipAbility ability) => schedule;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Me extends ChangeNotifier implements MemberSessionProvider {
  final int id;
  _Me(this.id);
  @override
  MemberProfile? get profile => MemberProfile(
    id: id,
    firstName: 'Yo',
    lastName: 'Mismo',
    fullName: 'Yo Mismo',
    documentNumber: '1',
  );
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

Future<void> _pumpDetail(
  WidgetTester tester, {
  required bool canSchedule,
  String status = 'published',
  int memberId = 1,
  bool overridden = true,
}) async {
  final repo = _lastRepo = _FakeRepo();
  repo.json = _json2(status: status, overridden: overridden);
  final provider = _provider(repo);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<WorshipAccessProvider>.value(
          value: _Gate(canSchedule) as WorshipAccessProvider,
        ),
        ChangeNotifierProvider<MemberSessionProvider>.value(
          value: _Me(memberId) as MemberSessionProvider,
        ),
      ],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      WorshipPlanDetailScreen(planId: 5, provider: provider),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}
