import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_competition.dart';
import '../game/challenge_game_card.dart';

/// The member's group: place, distance to the one ahead and days left.
class CompetitionMyUnitCard extends StatelessWidget {
  final ChallengeCompetitionDetail detail;

  const CompetitionMyUnitCard({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final u = detail.myUnit;
    final c = detail.competition;
    final rank = u.rank;
    final behind = u.behindBy;
    final finished = c.stage == CompetitionStage.finished;

    return ChallengeGameCard(
      highlighted: true,
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(u.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            if (rank != null)
              Text(
                context.tr('{r}.º de {t}').replaceAll('{r}', '$rank').replaceAll('{t}', '${c.totalUnits}'),
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: cs.primary),
              ),
            if (rank != null && rank > 1 && behind != null)
              Text(
                context.tr('a {p} pts del {r}.º').replaceAll('{p}', _fmt(behind)).replaceAll('{r}', '${rank - 1}'),
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              ),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(
            finished ? context.tr('Terminó') : context.tr('Termina en {n} días').replaceAll('{n}', '${c.daysLeft}'),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          Text(MaterialLocalizations.of(context).formatMediumDate(c.endsOn), style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        ]),
      ]),
    );
  }

  static String _fmt(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
}
