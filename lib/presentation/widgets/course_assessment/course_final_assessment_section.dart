import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/course.dart';
import '../../screens/course_assessment/assessment_routes.dart';
import 'assessment_card.dart';
import 'assessment_labels.dart';

/// Course grade (average of the best score of each evaluation) and the final exam.
class CourseFinalAssessmentSection extends StatelessWidget {
  final Course course;
  final VoidCallback onChanged;

  const CourseFinalAssessmentSection({super.key, required this.course, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final exam = course.finalAssessment;
    final grade = course.grade;
    final lastAttempt = exam?.lastAttemptId;
    if (!course.isEnrolled || (exam == null && grade == null)) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        Text(context.tr('Evaluaciones'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        if (grade != null) ...[
          const SizedBox(height: 4),
          Text(
            context.tr('Tu promedio: {p}%').replaceAll('{p}', AssessmentLabels.percent(grade)),
            style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
          ),
        ],
        if (exam != null) ...[
          const SizedBox(height: 10),
          AssessmentCard(
            summary: exam,
            onStart: () => openAssessment(context, exam.id, onFinished: onChanged),
            onViewResult: lastAttempt == null ? null : () => openAssessmentResult(context, lastAttempt, onFinished: onChanged),
          ),
        ],
      ],
    );
  }
}
