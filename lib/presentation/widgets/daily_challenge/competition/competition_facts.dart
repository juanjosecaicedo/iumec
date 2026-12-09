import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_competition.dart';
import 'competition_labels.dart';

/// Chips under the banner: who competes, seats and questions per day.
class CompetitionFacts extends StatelessWidget {
  final ChallengeCompetitionDetail detail;

  const CompetitionFacts({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final c = detail.competition;
    final unit = CompetitionLabels.unit(context, c);
    final facts = [
      '${c.betweenChurches ? context.tr('Entre iglesias') : context.tr('Entre células')} · ${c.totalUnits}',
      if (c.hasRepresentatives) ...[
        context.tr('{n} representantes por {unit}').replaceAll('{n}', '${c.seats}').replaceAll('{unit}', unit),
        CompetitionLabels.n(context, '{n} preguntas al día', detail.questionsPerDay),
      ] else
        context.tr('Con los puntos del reto diario'),
    ];

    return Wrap(spacing: 8, runSpacing: 8, children: [
      for (final fact in facts)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(999)),
          child: Text(fact, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
        ),
    ]);
  }
}
