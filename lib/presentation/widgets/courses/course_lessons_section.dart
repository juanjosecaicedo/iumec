import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/course.dart';
import '../../providers/courses_provider.dart';
import 'course_lesson_tile.dart';

/// "Lessons" title and one tile per lesson.
class CourseLessonsSection extends StatelessWidget {
  final Course course;
  final CoursesProvider provider;
  final int memberId;
  final ValueChanged<int> onOpenLesson;

  const CourseLessonsSection({
    super.key,
    required this.course,
    required this.provider,
    required this.memberId,
    required this.onOpenLesson,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.tr('Lecciones'), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        for (final l in course.lessons)
          CourseLessonTile(
            lesson: l,
            isEnrolled: course.isEnrolled,
            isCompleted: course.completedLessonIds.contains(l.id),
            isCompleting: provider.completingLessonId == l.id,
            onComplete: () => provider.completeLesson(lessonId: l.id, courseId: course.id, memberId: memberId),
            onTap: () => onOpenLesson(l.id),
          ),
      ],
    );
  }
}
