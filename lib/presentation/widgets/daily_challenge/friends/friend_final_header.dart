import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../game/challenge_game_card.dart';
import '../ranking/challenge_trophy.dart';
import 'friend_labels.dart';

/// "Terminó el reto": the winner with a trophy and, if the member won, the badge line.
class FriendFinalHeader extends StatelessWidget {
  final FriendChallengeDetail detail;

  const FriendFinalHeader({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final d = detail;
    final title = d.winnerName == null
        ? context.tr('Terminó sin ganador')
        : d.iWon && !d.summary.isTeams
            ? context.tr('¡Ganaste!')
            : FriendLabels.t(context, d.summary.isTeams ? '¡{name} ganaron!' : '¡Ganó {name}!', {'name': d.winnerName!});
    final mine = d.myTeam;
    final line = mine == null || mine.disqualified
        ? FriendLabels.t(context, '{n} días · {range}', {'n': d.summary.days, 'range': FriendLabels.range(context, d.summary.startsOn, d.summary.endsOn)})
        : FriendLabels.t(context, 'Tu equipo terminó con {avg} puntos de promedio y {b} de bono. Respondieron todos {f} de {n} días.',
            {'avg': FriendLabels.points(mine.average), 'b': mine.bonus, 'f': mine.fullDays, 'n': d.summary.days});

    return ChallengeGameCard(
      highlighted: d.iWon,
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        const ChallengeTrophy(size: 44),
        const SizedBox(height: 10),
        Text(
          FriendLabels.t(context, 'Terminó «{name}»', {'name': d.summary.name}),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
        ),
        const SizedBox(height: 4),
        Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(line, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, height: 1.45, color: cs.onSurfaceVariant)),
        if (d.iWon) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(999)),
            child: Text(
              context.tr('Suma para tu insignia «Campeón entre amigos»'),
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: cs.primary),
            ),
          ),
        ],
      ]),
    );
  }
}
