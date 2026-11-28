import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/daily_challenge.dart';

/// The member's choice and, when it was wrong, the correct one.
class ChallengeAnswerSummary extends StatelessWidget {
  final DailyChallengeQuestion question;
  final DailyChallengeAnswer answer;

  const ChallengeAnswerSummary({
    super.key,
    required this.question,
    required this.answer,
  });

  @override
  Widget build(BuildContext context) {
    final selected = question.optionById(answer.selectedOptionId);
    final correct = question.optionById(answer.correctOptionId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (selected != null)
          _AnswerBox(
            label: context.tr('Tu respuesta'),
            option: selected,
            positive: answer.isCorrect,
          ),
        if (!answer.isCorrect && correct != null) ...[
          const SizedBox(height: 8),
          _AnswerBox(
            label: context.tr('Respuesta correcta'),
            option: correct,
            positive: true,
          ),
        ],
      ],
    );
  }
}

class _AnswerBox extends StatelessWidget {
  final String label;
  final DailyChallengeOption option;
  final bool positive;

  const _AnswerBox({
    required this.label,
    required this.option,
    required this.positive,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: positive ? cs.primaryContainer : cs.errorContainer,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
        border: Border.all(color: positive ? cs.primary : cs.error, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: positive ? cs.primary : cs.onErrorContainer,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${option.letter} · ${option.text}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: positive ? cs.onPrimaryContainer : cs.onErrorContainer,
            ),
          ),
        ],
      ),
    );
  }
}
