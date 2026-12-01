import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/course.dart';
import '../../screens/course_assessment/assessment_routes.dart';
import '../../screens/course_discussion/lesson_discussion_screen.dart';
import '../course_assessment/assessment_card.dart';
import '../course_discussion/discussion_entry_tile.dart';

/// After the content: the lesson's evaluation and its discussion.
/// [onChanged] refreshes the course when the member comes back.
class CourseLessonActivities extends StatelessWidget {
  final CourseLesson lesson;
  final VoidCallback onChanged;

  const CourseLessonActivities({super.key, required this.lesson, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final assessment = lesson.assessment;
    final lastAttempt = assessment?.lastAttemptId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (assessment != null) ...[
          AssessmentCard(
            summary: assessment,
            onStart: () => openAssessment(context, assessment.id, onFinished: onChanged),
            onViewResult: lastAttempt == null ? null : () => openAssessmentResult(context, lastAttempt, onFinished: onChanged),
          ),
          const SizedBox(height: 12),
        ],
        DiscussionEntryTile(
          count: lesson.commentsCount,
          onTap: () async {
            await LessonDiscussionScreen.open(context, lessonId: lesson.id, lessonName: lesson.name);
            onChanged();
          },
        ),
      ],
    );
  }
}
