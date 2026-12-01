import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/courses_provider.dart';
import '../widgets/courses/course_lesson_activities.dart';
import '../widgets/courses/course_lesson_content_card.dart';
import '../widgets/courses/course_lesson_heading.dart';
import '../widgets/courses/course_lesson_resources_section.dart';
import '../widgets/courses/course_lesson_video_section.dart';

class CourseLessonDetailScreen extends StatelessWidget {
  final int courseId;
  final int lessonId;
  final int memberId;

  const CourseLessonDetailScreen({
    super.key,
    required this.courseId,
    required this.lessonId,
    required this.memberId,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CoursesProvider>();
    final c = p.selectedCourse;
    final lesson = c?.lessons.where((l) => l.id == lessonId).firstOrNull;
    if (c == null || lesson == null) {
      return Scaffold(
        appBar: AppBar(title: Text(context.tr('Lección'))),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final isCompleted = c.completedLessonIds.contains(lesson.id);
    final isCompleting = p.completingLessonId == lesson.id;

    return Scaffold(
      appBar: AppBar(title: Text('${context.tr('Lección')} #${lesson.order}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CourseLessonHeading(lesson: lesson),
          if (lesson.hasVideo) ...[
            const SizedBox(height: 16),
            CourseLessonVideoSection(
              lesson: lesson,
              onVideoStarted: () => p.recordVideoView(lessonId: lesson.id, courseId: courseId, memberId: memberId),
            ),
          ],
          const SizedBox(height: 16),
          CourseLessonContentCard(content: lesson.content),
          if (lesson.resources.isNotEmpty) ...[
            const SizedBox(height: 16),
            CourseLessonResourcesSection(resources: lesson.resources),
          ],
          if (c.isEnrolled) ...[
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: isCompleted || isCompleting
                    ? null
                    : () => p.completeLesson(lessonId: lesson.id, courseId: courseId, memberId: memberId),
                icon: Icon(isCompleted ? Icons.check_circle : Icons.check),
                label: Text(isCompleted ? context.tr('Lección Completada') : context.tr('Marcar como Completada')),
              ),
            ),
            const SizedBox(height: 16),
            CourseLessonActivities(
              lesson: lesson,
              onChanged: () => p.loadDetail(courseId: courseId, memberId: memberId, silent: true),
            ),
          ],
        ],
      ),
    );
  }
}
