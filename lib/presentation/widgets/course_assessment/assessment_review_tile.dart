import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/course_assessment.dart';

/// One reviewed question: the options with the correct one and the member's
/// choice marked, and the explanation when there is one.
class AssessmentReviewTile extends StatelessWidget {
  final AssessmentReviewItem item;

  const AssessmentReviewTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        side: BorderSide(color: cs.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(item.isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    color: item.isCorrect ? cs.primary : cs.error, size: 22),
                const SizedBox(width: 8),
                Expanded(child: Text('${item.number}. ${item.prompt}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
              ],
            ),
            const SizedBox(height: 10),
            for (final o in item.options) _OptionRow(option: o, item: item),
            if (item.selectedOptionId == null)
              Text(context.tr('No respondiste esta pregunta.'), style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
            if (item.explanation?.trim().isNotEmpty ?? false) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.surfaceContainer,
                  borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
                ),
                child: Text(item.explanation!, style: const TextStyle(fontSize: 14, height: 1.45)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  final AssessmentOption option;
  final AssessmentReviewItem item;

  const _OptionRow({required this.option, required this.item});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final correct = option.id == item.correctOptionId;
    final wrongPick = option.id == item.selectedOptionId && !correct;
    final color = correct ? cs.primary : wrongPick ? cs.error : cs.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(correct ? Icons.check_rounded : wrongPick ? Icons.close_rounded : Icons.circle_outlined, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text('${option.letter}. ${option.text}',
                style: TextStyle(fontSize: 14.5, color: correct || wrongPick ? color : cs.onSurface, fontWeight: correct ? FontWeight.w700 : FontWeight.w400)),
          ),
        ],
      ),
    );
  }
}
