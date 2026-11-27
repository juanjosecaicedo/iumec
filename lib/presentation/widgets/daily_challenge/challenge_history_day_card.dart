import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_challenge.dart';
import '../../../domain/entities/daily_challenge_ranking.dart';
import 'challenge_labels.dart';

/// An earlier day: each question with its result, or a button to practice it.
class ChallengeHistoryDayCard extends StatelessWidget {
  final DailyChallengeHistoryDay day;
  final ValueChanged<DailyChallengeQuestion> onOpen;

  const ChallengeHistoryDayCard({super.key, required this.day, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ChallengeLabels.date(context, day.date),
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant),
          ),
          for (final question in day.questions) ...[
            const SizedBox(height: 10),
            Text(question.question ?? '', style: const TextStyle(fontSize: 15, height: 1.35, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            _QuestionStatus(question: question, onOpen: () => onOpen(question)),
          ],
        ],
      ),
    );
  }
}

class _QuestionStatus extends StatelessWidget {
  final DailyChallengeQuestion question;
  final VoidCallback onOpen;

  const _QuestionStatus({required this.question, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final answer = question.answer;
    if (answer == null) {
      return OutlinedButton(
        onPressed: onOpen,
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
        child: Text(context.tr('Practicar')),
      );
    }
    final ok = answer.isCorrect;
    final label = answer.isPractice
        ? (ok ? context.tr('Práctica · Acertaste') : context.tr('Práctica · Fallaste'))
        : '${ok ? context.tr('Acertaste') : context.tr('Fallaste')} · +${answer.pointsAwarded}';

    return InkWell(
      onTap: onOpen,
      borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: ok ? cs.primaryContainer : cs.errorContainer,
          borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: ok ? cs.primary : cs.onErrorContainer,
          ),
        ),
      ),
    );
  }
}
