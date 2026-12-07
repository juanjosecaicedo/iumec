import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_groups.dart';
import 'challenge_game_card.dart';

/// The member's cell in a competition: place, score, today's participation,
/// group streak and their own contribution.
class ChallengeMyGroupCard extends StatelessWidget {
  final ChallengeGroupCompetition competition;

  const ChallengeMyGroupCard({super.key, required this.competition});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mine = competition.myGroup;
    final scoreLabel = competition.scoring == 'average' ? context.tr('promedio') : context.tr('puntos');

    Widget stat(String value, String label) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(12)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              Text(label, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ]),
          ),
        );

    return ChallengeGameCard(
      highlighted: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(14)),
              child: Text('${mine.rank}.º', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: cs.primary)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(mine.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                Text(
                  context.tr('{n} miembros').replaceAll('{n}', '${mine.membersCount}'),
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                ),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(_score(mine.score), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              Text(scoreLabel, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ]),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            stat('${mine.answeredToday}/${mine.membersCount}', context.tr('Hoy')),
            const SizedBox(width: 8),
            stat(context.tr('{n} días').replaceAll('{n}', '${mine.groupStreak}'), context.tr('Racha grupal')),
            const SizedBox(width: 8),
            stat('${competition.myPoints}', context.tr('Tu aporte')),
          ]),
          if (competition.behindBy != null && competition.aheadName != null) ...[
            const SizedBox(height: 12),
            Text(
              context
                  .tr('Faltan {n} puntos para alcanzar a {name}.')
                  .replaceAll('{n}', _score(competition.behindBy!))
                  .replaceAll('{name}', competition.aheadName!),
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }

  static String _score(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
}
