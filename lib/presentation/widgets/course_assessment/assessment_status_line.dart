import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/course_assessment.dart';
import 'assessment_labels.dart';

/// One line under the facts: passed with its grade, why it is locked,
/// or how many attempts remain.
class AssessmentStatusLine extends StatelessWidget {
  final AssessmentSummary summary;

  const AssessmentStatusLine({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final best = summary.bestScore;
    final (IconData icon, String text, Color color) = summary.passed
        ? (Icons.verified_rounded, '${context.tr('Aprobada')} · ${AssessmentLabels.bestScore(context, best ?? 0)}', cs.primary)
        : summary.isRunning
            ? (Icons.play_circle_outline_rounded, context.tr('Tienes un intento en curso.'), cs.onSurface)
            : summary.isLocked || summary.isExhausted
                ? (Icons.lock_outline_rounded, AssessmentLabels.blocked(context, summary.blockReason) ?? '', cs.onSurfaceVariant)
                : (
                    Icons.replay_rounded,
                    [
                      if (best != null) AssessmentLabels.bestScore(context, best),
                      AssessmentLabels.attemptsLeft(context, summary.attemptsLeft),
                    ].join(' · '),
                    cs.onSurfaceVariant,
                  );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 13.5, height: 1.35, color: color, fontWeight: summary.passed ? FontWeight.w600 : FontWeight.w500),
          ),
        ),
      ],
    );
  }
}
