import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import 'friend_answer_today_button.dart';
import 'friend_labels.dart';
import 'friend_layout.dart';
import 'friend_race.dart';
import 'friend_team_today.dart';
import 'friend_teams_table.dart';

/// Teams against teams while it runs: the race, today's team and the table.
class FriendLiveTeamsView extends StatelessWidget {
  final FriendChallengeDetail detail;

  const FriendLiveTeamsView({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final d = detail;
    final mine = d.myTeam;
    final hint = d.me.rank == 1
        ? context.tr('¡Tu equipo va en primer lugar!')
        : FriendLabels.t(context, 'A {p} pts de {name}', {'p': FriendLabels.points(d.me.gap ?? 0), 'name': d.me.aheadName ?? ''});

    return FriendLayout(
      detail: d,
      height: 300,
      scene: (wide) => FriendRace(detail: d, wide: wide),
      panel: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        FriendAnswerTodayButton(tone: LuminaFaithDesignSystem.friendCover(d.summary.cover), padding: const EdgeInsets.only(bottom: 14)),
        if (mine != null) ...[
          FriendTeamToday(team: mine, bonus: d.bonus, canNudge: d.can.nudge, hint: hint),
          const SizedBox(height: 18),
        ],
        FriendTeamsTable(detail: d),
        if (mine != null) ...[
          const SizedBox(height: 7),
          Text(context.tr('Un empujón por compañero al día. Le llega un push.'), style: GamePalette.text(13, color: GamePalette.of(context).muted)),
        ],
      ]),
    );
  }
}
