import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_competition.dart';

/// Filled slots of today's round and the reminder that only representatives answer.
class CompetitionRoundHeader extends StatelessWidget {
  final CompetitionRoundSummary summary;
  final String unitName;

  const CompetitionRoundHeader({super.key, required this.summary, required this.unitName});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        for (var i = 0; i < summary.total; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                color: i < summary.answered ? cs.primary : cs.surfaceContainer,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ],
      ]),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(12)),
        child: Text(
          context
              .tr('Solo los representantes ven estas preguntas. Tus puntos suman al promedio de {unit}. Cierra hoy a medianoche.')
              .replaceAll('{unit}', unitName),
          style: TextStyle(fontSize: 13, height: 1.4, color: cs.onSurfaceVariant),
        ),
      ),
    ]);
  }
}
