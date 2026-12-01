import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/course_assessment.dart';
import 'assessment_labels.dart';

/// Questions, passing score and time limit as small icon + text pairs.
class AssessmentFacts extends StatelessWidget {
  final AssessmentSummary summary;

  const AssessmentFacts({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final limit = summary.timeLimitMinutes;
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        _Fact(icon: Icons.help_outline_rounded, text: AssessmentLabels.questions(context, summary.questionsCount)),
        _Fact(icon: Icons.flag_outlined, text: AssessmentLabels.passWith(context, summary.passingScore)),
        if (limit != null) _Fact(icon: Icons.timer_outlined, text: AssessmentLabels.minutes(context, limit)),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Fact({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 13, color: color)),
      ],
    );
  }
}
