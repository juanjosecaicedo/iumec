import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_competition.dart';
import '../game/challenge_game_card.dart';
import 'competition_labels.dart';

/// How the winner is decided, with the prize and a link to the standings.
class CompetitionHowToWin extends StatelessWidget {
  final ChallengeCompetitionDetail detail;
  final VoidCallback onStandings;

  const CompetitionHowToWin({super.key, required this.detail, required this.onStandings});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final c = detail.competition;
    final unit = CompetitionLabels.unit(context, c);
    final text = c.hasRepresentatives
        ? context.tr('Gana la {unit} con el mejor promedio de puntos de sus representantes en las preguntas de la competencia. Si a una {unit} le falta un representante, el promedio no la castiga.')
        : context.tr('Gana la {unit} que más puntos sume en el reto diario durante la competencia.');

    return ChallengeGameCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.tr('Cómo se gana'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(text.replaceAll('{unit}', unit), style: TextStyle(fontSize: 14, height: 1.4, color: cs.onSurfaceVariant)),
        if (detail.prize != null && detail.prize!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(context.tr('Premio: {prize}').replaceAll('{prize}', detail.prize!), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ],
        const SizedBox(height: 4),
        TextButton(
          onPressed: onStandings,
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
          child: Text(context.tr('Ver clasificación')),
        ),
      ]),
    );
  }
}
