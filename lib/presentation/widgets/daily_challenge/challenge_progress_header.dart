import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_challenge_summary.dart';
import 'motion/challenge_motion.dart';

/// "Reto de hoy" with one bar per question: done in green, current in ink.
class ChallengeProgressHeader extends StatelessWidget {
  final DailyChallengeToday today;

  const ChallengeProgressHeader({super.key, required this.today});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final total = today.questions.length;
    final done = today.answeredCount;
    final label = context
        .tr('{done} de {total} completadas')
        .replaceAll('{done}', '$done')
        .replaceAll('{total}', '$total');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.tr('Reto de hoy'),
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            if (total > 1)
              Text(label, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
          ],
        ),
        if (total > 1) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < total; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: AnimatedContainer(
                    duration: ChallengeMotion.of(context, ChallengeMotion.normal),
                    curve: ChallengeMotion.change,
                    height: 6,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: today.questions[i].isAnswered
                          ? cs.primary
                          : today.questions[i].isCurrent
                              ? cs.onSurface
                              : cs.outlineVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
