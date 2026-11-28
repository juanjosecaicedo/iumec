import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_challenge.dart';
import 'challenge_labels.dart';

/// The open question of the day with its main call to action.
class ChallengeCurrentCard extends StatelessWidget {
  final DailyChallengeQuestion question;
  final VoidCallback onAnswer;

  const ChallengeCurrentCard({
    super.key,
    required this.question,
    required this.onAnswer,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final overline = question.total > 1
        ? ChallengeLabels.questionOf(context, question.number, question.total)
        : context.tr('Pregunta de hoy');

    return Container(
      padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm + 2),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusXl - 4),
        border: Border.all(color: cs.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  overline.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w600,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              _Chip(
                ChallengeLabels.difficultyWithPoints(
                  context,
                  question.difficulty,
                  question.points,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            question.question ?? '',
            style: const TextStyle(fontSize: 19, height: 1.35, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onAnswer,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(context.tr('Responder ahora')),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded, size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip(this.label);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
      ),
      child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
    );
  }
}
