import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/course_assessment.dart';
import 'assessment_facts.dart';
import 'assessment_labels.dart';
import 'assessment_status_line.dart';

/// Evaluation of a lesson or the final exam, with its main action.
class AssessmentCard extends StatelessWidget {
  final AssessmentSummary summary;
  final VoidCallback? onStart;
  final VoidCallback? onViewResult;

  const AssessmentCard({super.key, required this.summary, this.onStart, this.onViewResult});

  String _action(BuildContext context) {
    if (summary.isRunning) return context.tr('Continuar evaluación');
    if (summary.attemptsUsed > 0) return context.tr('Intentar de nuevo');
    return context.tr('Presentar evaluación');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final passed = summary.passed;
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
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
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: passed ? cs.primaryContainer : cs.surfaceContainer),
                  child: Icon(passed ? Icons.emoji_events_outlined : Icons.quiz_outlined, color: passed ? cs.primary : cs.onSurface),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AssessmentLabels.kind(context, summary), style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
                      Text(summary.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AssessmentFacts(summary: summary),
            const SizedBox(height: 10),
            AssessmentStatusLine(summary: summary),
            if (summary.canStart || summary.lastAttemptId != null) const SizedBox(height: 14),
            if (summary.canStart && !passed)
              SizedBox(
                width: double.infinity,
                child: FilledButton(onPressed: onStart, child: Text(_action(context))),
              ),
            if (summary.lastAttemptId != null && onViewResult != null)
              SizedBox(
                width: double.infinity,
                child: TextButton(onPressed: onViewResult, child: Text(context.tr('Ver mi último resultado'))),
              ),
          ],
        ),
      ),
    );
  }
}
