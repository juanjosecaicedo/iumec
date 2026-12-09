import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_competition.dart';
import 'competition_labels.dart';

/// Application, voting and competition, numbered, marking the current one.
class CompetitionStageList extends StatelessWidget {
  final ChallengeCompetitionDetail detail;

  const CompetitionStageList({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final c = detail.competition;
    final unit = CompetitionLabels.unit(context, c);
    final steps = [
      if (c.hasRepresentatives) ...[
        (CompetitionStage.applications, context.tr('Postulación'), CompetitionLabels.range(context, detail.applicationsStartOn, detail.applicationsEndOn),
            context.tr('Los miembros se postulan para representar a su {unit}.').replaceAll('{unit}', unit)),
        (CompetitionStage.voting, context.tr('Votación'), CompetitionLabels.range(context, detail.votingStartOn, detail.votingEndOn),
            context.tr('Cada miembro vota por los postulados de su {unit}: un voto por persona, hasta {n}.').replaceAll('{unit}', unit).replaceAll('{n}', '${c.seats}')),
      ],
      (CompetitionStage.active, context.tr('Competencia'), CompetitionLabels.range(context, c.startsOn, c.endsOn),
          c.hasRepresentatives
              ? context.tr('Los {n} elegidos responden {q} preguntas al día. Los demás siguen la clasificación.').replaceAll('{n}', '${c.seats}').replaceAll('{q}', '${detail.questionsPerDay}')
              : context.tr('Cada punto del reto diario suma a tu {unit}.').replaceAll('{unit}', unit)),
    ];

    return Column(children: [
      for (final (i, step) in steps.indexed) _StageRow(number: i + 1, stage: step.$1, title: step.$2, when: step.$3, text: step.$4, current: c.stage),
    ]);
  }
}

class _StageRow extends StatelessWidget {
  final int number;
  final CompetitionStage stage;
  final CompetitionStage current;
  final String title;
  final String when;
  final String text;

  const _StageRow({required this.number, required this.stage, required this.current, required this.title, required this.when, required this.text});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final now = stage == current;
    final done = current.index > stage.index && !(stage == CompetitionStage.active && current == CompetitionStage.scheduled);
    final state = now ? context.tr('En curso') : done ? context.tr('Terminada') : context.tr('Próxima');

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: now ? cs.primaryContainer : cs.surface,
            border: Border.all(color: now ? cs.primary : cs.outlineVariant),
          ),
          child: done
              ? Icon(Icons.check_rounded, size: 16, color: cs.onSurface)
              : Text('$number', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: now ? cs.primary : cs.onSurfaceVariant)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text('$title · $when', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
              Text(state, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: now ? cs.primary : cs.onSurfaceVariant)),
            ]),
            const SizedBox(height: 2),
            Text(text, style: TextStyle(fontSize: 13, height: 1.35, color: cs.onSurfaceVariant)),
          ]),
        ),
      ]),
    );
  }
}
