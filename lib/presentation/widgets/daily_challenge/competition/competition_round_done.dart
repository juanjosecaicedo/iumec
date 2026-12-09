import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_competition.dart';
import '../game/challenge_glyph.dart';

/// Today's round is complete: the points it added and what comes next.
class CompetitionRoundDone extends StatelessWidget {
  final CompetitionRoundSummary summary;
  final VoidCallback onStandings;

  const CompetitionRoundDone({super.key, required this.summary, required this.onStandings});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final empty = summary.total == 0;
    final last = summary.number >= summary.rounds;

    return ListView(padding: const EdgeInsets.fromLTRB(24, 48, 24, 24), children: [
      Center(
        child: Container(
          width: 80,
          height: 80,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: cs.primaryContainer),
          child: ChallengeGlyph(ChallengeGlyphKind.flag, size: 40, color: cs.primary),
        ),
      ),
      const SizedBox(height: 16),
      Text(
        empty ? context.tr('Hoy no hay preguntas') : context.tr('¡Ronda completa!'),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 6),
      Text(
        empty
            ? context.tr('Vuelve mañana para la siguiente ronda.')
            : context
                .tr(last ? 'Sumaste {p} puntos hoy. Era la última ronda: mira cómo quedó tu grupo.' : 'Sumaste {p} puntos hoy. Mañana abre la siguiente ronda.')
                .replaceAll('{p}', '${summary.pointsToday}'),
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 15, height: 1.45, color: cs.onSurfaceVariant),
      ),
      const SizedBox(height: 28),
      FilledButton(onPressed: onStandings, style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)), child: Text(context.tr('Ver clasificación'))),
    ]);
  }
}
