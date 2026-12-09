import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../../providers/friend_challenge_provider.dart';
import 'friend_answer_today_button.dart';
import 'friend_labels.dart';
import 'friend_my_place_card.dart';
import 'friend_rank_row.dart';

/// Everyone on their own: the member's place on top and the mini league.
class FriendLiveSoloView extends StatelessWidget {
  final FriendChallengeDetail detail;

  const FriendLiveSoloView({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final d = detail;
    final me = d.players.where((p) => p.isMe).firstOrNull;
    final provider = context.watch<FriendChallengeProvider>();
    final hint = d.me.rank == 1
        ? context.tr('¡Vas en el primer lugar!')
        : FriendLabels.t(context, 'A {p} pts del puesto #{r}', {'p': FriendLabels.points(d.me.gap ?? 0), 'r': (d.me.rank ?? 2) - 1});

    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 28), children: [
      Text(
        FriendLabels.t(context, 'Todos contra todos · Día {d} de {n}', {'d': d.summary.dayNumber ?? 1, 'n': d.summary.days}),
        style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
      ),
      const SizedBox(height: 10),
      if (me != null) FriendMyPlaceCard(rank: d.me.rank, title: '${context.tr('Tú')} · ${me.name}', hint: hint, value: '${me.points}'),
      for (final p in d.players)
        FriendRankRow(
          rank: p.rank ?? 0,
          name: p.isMe ? '${p.name} (${context.tr('tú')})' : p.name,
          subtitle: [if (p.church != null) p.church!, p.answeredToday ? context.tr('Ya respondió hoy') : context.tr('Aún no responde hoy')].join(' · '),
          value: '${p.points}',
          leading: !p.isMe && !p.answeredToday && d.can.nudge && !p.nudged
              ? OutlinedButton(
                  onPressed: provider.busy ? null : () => provider.nudge(p.memberId),
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 36), padding: const EdgeInsets.symmetric(horizontal: 10)),
                  child: Text(context.tr('Empujón')),
                )
              : null,
        ),
      const FriendAnswerTodayButton(),
    ]);
  }
}
