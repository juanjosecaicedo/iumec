import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:iumec/domain/entities/daily_challenge_groups.dart';
import 'package:iumec/domain/entities/daily_challenge_league.dart';
import 'package:iumec/domain/entities/friend_challenge.dart';
import 'package:iumec/presentation/screens/daily_challenge/daily_challenge_league_result_screen.dart';
import 'package:iumec/presentation/widgets/daily_challenge/cells/cell_panel.dart';
import 'package:iumec/presentation/widgets/daily_challenge/cells/cell_scene.dart';
import 'package:iumec/presentation/widgets/daily_challenge/friends/friend_create_form.dart';
import 'package:iumec/presentation/widgets/daily_challenge/friends/friend_create_values.dart';
import 'package:iumec/presentation/widgets/daily_challenge/friends/friend_invite_plan.dart';
import 'package:iumec/presentation/widgets/daily_challenge/friends/friend_preview.dart';
import 'package:iumec/presentation/widgets/daily_challenge/friends/friends_list.dart';
import 'package:iumec/presentation/widgets/daily_challenge/league/league_panel.dart';
import 'package:iumec/presentation/widgets/daily_challenge/league/league_scene.dart';
import 'package:iumec/presentation/widgets/games/art/cup_art.dart';
import 'package:iumec/presentation/widgets/games/art/game_svg.dart';
import 'package:iumec/presentation/widgets/games/stage/game_stage_layout.dart';
import 'package:material_ui/material_ui.dart';

const _sizes = [Size(360, 600), Size(390, 844), Size(768, 1024), Size(1280, 800)];
const _divisions = ['Semilla', 'Brote', 'Espiga', 'Olivo', 'Cedro', 'Corona'];

final _league = ChallengeLeague(
  enabled: true,
  joined: true,
  division: 3,
  divisionName: 'Espiga',
  divisions: _divisions,
  promote: 2,
  demote: 1,
  rank: 2,
  total: 4,
  zone: 'promote',
  rows: [
    for (var i = 1; i <= 4; i++)
      ChallengeLeagueRow(rank: i, displayName: 'Persona $i', churchName: 'IUMEC Guachené Luz y Verdad', points: 1300 - i * 100, isMe: i == 2, zone: i <= 2 ? 'promote' : (i == 4 ? 'demote' : null)),
  ],
);

ChallengeLeagueOutcome _outcome(String result, int from, int to) => ChallengeLeagueOutcome(
      weekStart: DateTime(2026, 12, 14),
      weekEnd: DateTime(2026, 12, 20),
      result: result,
      fromDivision: _divisions[from - 1],
      toDivision: _divisions[to - 1],
      fromLevel: from,
      toLevel: to,
      position: 1,
      points: 1325,
      daysAnswered: 7,
    );

ChallengeGroupStanding _cell(int rank, {bool mine = false, int members = 12}) => ChallengeGroupStanding(
      rank: rank, groupId: rank, name: 'Célula $rank', membersCount: members, score: 40.0 - rank, answeredToday: 8, groupStreak: 6, isMine: mine);

FriendChallengeSummary _challenge(int id, String cover, FriendStage stage) => FriendChallengeSummary(
      id: id, name: 'Reto $id', cover: cover, isTeams: id.isEven, network: false, stage: stage,
      startsOn: DateTime(2026, 12, 28), endsOn: DateTime(2027, 1, 10), days: 14, dayNumber: 5, daysToStart: 3, playersCount: 8,
      myRank: 2, iWon: stage == FriendStage.finished, invitedBy: 'Rebeca T.', asCaptain: true);

Widget _app(Widget body) => MaterialApp(
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(body: body),
    );

/// Every size without anything overflowing.
void _fits(String what, Widget Function() build, [void Function()? check]) {
  for (final size in _sizes) {
    testWidgets('$what fits at ${size.width.round()} px', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_app(build()));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      check?.call();
      await tester.pumpWidget(const SizedBox());
    });
  }
}

GameStageLayout _stage(double height, Widget Function(bool) scene, Widget panel) =>
    GameStageLayout(color: Colors.black, height: height, bar: const SizedBox(height: 44), scene: scene, panel: panel);

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('es', null);
  });

  test('the cup and the envelope can be read', () {
    for (final shape in [...cupArt, ...envelopeArt]) {
      expect(gamePath(shape.d).computeMetrics(), isNotEmpty, reason: shape.d);
    }
  });

  test('the member takes a place, and so does each person picked', () {
    final draft = FriendCreateValues().draft(const FriendRules());
    final plan = FriendInvitePlan(draft: draft, team: {for (var i = 1; i <= 5; i++) i: 'Persona $i'}, rivals: {9: 'Rebeca T.'});
    expect((plan.limit, plan.teamSeats.length, plan.full, plan.rivalSeats.length, plan.total), (6, 6, true, 1, 6));
  });

  _fits('the league', () => _stage(330, (wide) => LeagueScene(league: _league, wide: wide), LeaguePanel(league: _league)), () {
    expect(find.text('Vas a subir a la Liga Olivo'), findsOneWidget);
    expect(find.text('Hasta aquí suben a Olivo'), findsOneWidget);
  });

  for (final (result, from, to) in const [('promoted', 2, 3), ('stayed', 3, 3), ('demoted', 6, 5)]) {
    _fits('the result of the league ($result)', () => DailyChallengeLeagueResultScreen(outcome: _outcome(result, from, to)), () {
      expect(find.text('Continuar'), findsOneWidget);
      expect(find.text('Del 14 al 20 de diciembre'), findsOneWidget);
    });
  }

  for (final members in const [3, 12, 45]) {
    final mine = _cell(2, mine: true, members: members);
    final competition = ChallengeGroupCompetition(
      id: 1, name: 'Navidad en la Palabra', prize: 'Desayuno', scoring: 'average', startsOn: DateTime(2026, 12, 14), endsOn: DateTime(2026, 12, 31),
      status: 'active', daysLeft: 4, totalGroups: 3, myGroup: mine, myPoints: 52, behindBy: 2.8, aheadName: 'Célula 1', standings: [_cell(1), mine, _cell(3)]);
    _fits('a cell of $members', () => _stage(266, (wide) => CellScene(group: mine, wide: wide), CellPanel(competition: competition)));
  }

  FriendsList friends(FriendChallengeList list) =>
      FriendsList(list: list, busy: false, onRefresh: () async {}, onOpen: (_) {}, onDecline: (_) {}, onCreate: () {});
  _fits('the start without challenges', () => friends(const FriendChallengeList(invitations: [], challenges: [], rules: FriendRules(), created: 0, joined: 0)));
  _fits('the list of challenges', () => friends(FriendChallengeList(
        invitations: [_challenge(1, 'mountain', FriendStage.lobby)],
        challenges: [for (final (i, stage) in FriendStage.values.indexed) _challenge(i + 2, 'crown', stage)],
        rules: const FriendRules(),
        created: 1,
        joined: 3,
      )));

  for (final teams in const [true, false]) {
    _fits('a new challenge (teams: $teams)', () {
      final values = FriendCreateValues()..setTeams(teams);
      return Form(
        child: _stage(
          262,
          (wide) => FriendPreview(cover: values.cover, name: 'Copa de los Salmos', detail: 'Equipos de hasta 6', wide: wide),
          FriendCreateForm(values: values, rules: const FriendRules(), tone: Colors.black, onNext: () {}),
        ),
      );
    });
  }
}
