import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_league.dart';
import '../motion/challenge_confetti.dart';

/// The two divisions with an arrow, the headline and last week's numbers.
class ChallengeLeagueOutcomeView extends StatelessWidget {
  final ChallengeLeagueOutcome outcome;

  const ChallengeLeagueOutcomeView({super.key, required this.outcome});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dates = MaterialLocalizations.of(context);
    final up = outcome.result == 'promoted';
    final range = '${dates.formatShortMonthDay(outcome.weekStart)} – ${dates.formatShortMonthDay(outcome.weekEnd)}';
    final (title, body) = switch (outcome.result) {
      'promoted' => ('¡Subiste a la Liga {name}!', 'Terminaste en el puesto {pos}. Esta semana compites en una división más alta.'),
      'demoted' => ('Esta semana vuelves a la Liga {name}', 'Cada semana es una nueva oportunidad. Responde a diario y vuelve a subir.'),
      _ => ('Sigues en la Liga {name}', 'Terminaste en el puesto {pos}. ¡A por el ascenso esta semana!'),
    };
    String fill(String text) => context.tr(text).replaceAll('{name}', outcome.toDivision).replaceAll('{pos}', '${outcome.position ?? '-'}');

    Widget badge(String name, bool target) => Container(
          constraints: const BoxConstraints(minWidth: 96),
          height: 96,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: target && up ? cs.primaryContainer : cs.surfaceContainer,
            border: target ? Border.all(color: up ? cs.primary : cs.outline, width: 2) : null,
          ),
          child: Text(name, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: target && up ? cs.primary : cs.onSurface)),
        );

    Widget stat(String value, String label) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(border: Border.all(color: cs.outlineVariant), borderRadius: BorderRadius.circular(14)),
            child: Column(children: [
              Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              Text(label, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ]),
          ),
        );

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      children: [
        Text(range.toUpperCase(), textAlign: TextAlign.center, style: TextStyle(fontSize: 13, letterSpacing: 1, fontWeight: FontWeight.w700, color: cs.onSurfaceVariant)),
        const SizedBox(height: 24),
        ChallengeConfetti(
          play: up,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            badge(outcome.fromDivision, false),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Icon(Icons.arrow_forward_rounded, color: cs.onSurfaceVariant)),
            badge(outcome.toDivision, true),
          ]),
        ),
        const SizedBox(height: 24),
        Text(fill(title), textAlign: TextAlign.center, style: const TextStyle(fontSize: 28, height: 1.2, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(fill(body), textAlign: TextAlign.center, style: TextStyle(fontSize: 15, height: 1.4, color: cs.onSurfaceVariant)),
        const SizedBox(height: 24),
        Row(children: [
          stat(outcome.position == null ? '—' : '${outcome.position}.º', context.tr('Puesto')),
          const SizedBox(width: 8),
          stat('${outcome.points}', context.tr('Puntos')),
          const SizedBox(width: 8),
          stat('${outcome.daysAnswered}/7', context.tr('Días')),
        ]),
      ],
    );
  }
}
