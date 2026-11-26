import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../providers/courses_provider.dart';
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
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('${context.tr('Lección')} #${lesson.order}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(lesson.name,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              if (lesson.durationMinutes != null)
                Text('${lesson.durationMinutes} min', style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
              if (lesson.hasVideo)
                Text('${context.tr('Visto')}: ${lesson.videoViewsCount}',
                    style: TextStyle(fontSize: 12.5, color: cs.primary, fontWeight: FontWeight.w600)),
            ],
          ),
          if (lesson.hasVideo) ...[
            const SizedBox(height: 16),
            CourseLessonVideoSection(
              lesson: lesson,
              onVideoStarted: () => p.recordVideoView(lessonId: lesson.id, courseId: courseId, memberId: memberId),
            ),
          ],
          const SizedBox(height: 16),
          Text(context.tr('Contenido'), style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.7)),
            ),
            child: Text(
              (lesson.content?.trim().isNotEmpty ?? false) ? lesson.content! : context.tr('Sin contenido descriptivo.'),
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),
          ),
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
          ],
        ],
      ),
    );
  }
}
