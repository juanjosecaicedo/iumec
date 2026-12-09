import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import 'friend_answer_today_button.dart';
import 'friend_labels.dart';
import 'friend_my_place_card.dart';
import 'friend_rank_row.dart';
import 'friend_team_today.dart';

/// Teams running: the member's team on top, the standings and their team today.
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

    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 28), children: [
      Text(
        FriendLabels.t(context, 'Día {d} de {n} · termina el {date}', {'d': d.summary.dayNumber ?? 1, 'n': d.summary.days, 'date': FriendLabels.day(context, d.summary.endsOn)}),
        style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 10),
      if (mine != null)
        FriendMyPlaceCard(rank: d.me.rank, title: FriendLabels.t(context, '{team} · tu equipo', {'team': mine.name}), hint: hint, value: FriendLabels.points(mine.score)),
      Text(context.tr('Clasificación'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      for (final t in d.teams)
        FriendRankRow(
          rank: t.rank,
          dimmed: t.disqualified,
          name: t.isMine ? FriendLabels.t(context, '{team} (tu equipo)', {'team': t.name}) : t.name,
          subtitle: t.disqualified
              ? context.tr('No compite: le faltó gente')
              : FriendLabels.t(context, '{n} personas · {a} de {n} respondieron hoy', {'n': t.members.length, 'a': t.answeredToday}),
          value: FriendLabels.points(t.score),
          valueNote: FriendLabels.t(context, '{avg} + {b} bono', {'avg': FriendLabels.points(t.average), 'b': t.bonus}),
        ),
      if (mine != null) ...[
        const SizedBox(height: 8),
        FriendTeamToday(team: mine, bonus: d.bonus, canNudge: d.can.nudge),
      ],
      const FriendAnswerTodayButton(),
    ]);
  }
}
