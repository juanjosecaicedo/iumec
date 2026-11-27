import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_challenge.dart';
import 'challenge_labels.dart';

/// A compact row for a question already answered or still locked.
class ChallengeQuestionTile extends StatelessWidget {
  final DailyChallengeQuestion question;
  final VoidCallback? onTap;

  const ChallengeQuestionTile({super.key, required this.question, this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final answer = question.answer;
    final locked = question.isLocked;
    final correct = answer?.isCorrect ?? false;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: locked ? null : onTap,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
            border: Border.all(color: locked ? cs.outline : cs.outlineVariant),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: locked
                    ? cs.surfaceContainer
                    : (correct ? cs.primaryContainer : cs.errorContainer),
                foregroundColor: locked
                    ? cs.onSurfaceVariant
                    : (correct ? cs.primary : cs.onErrorContainer),
                child: locked
                    ? Text('${question.number}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700))
                    : Icon(correct ? Icons.check_rounded : Icons.close_rounded, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ChallengeLabels.questionOf(context, question.number, question.total),
                      style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
                    ),
                    Text(
                      locked
                          ? context.tr('Se desbloquea al responder la anterior')
                          : (question.question ?? ''),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: locked ? cs.onSurfaceVariant : cs.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              if (locked)
                Icon(Icons.lock_outline_rounded, size: 18, color: cs.onSurfaceVariant)
              else
                Text(
                  '+${answer?.pointsAwarded ?? 0}',
                  style: TextStyle(fontWeight: FontWeight.w700, color: correct ? cs.primary : cs.onSurfaceVariant),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
