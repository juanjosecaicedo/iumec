import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/course.dart';

/// Lesson name with its duration and how many times its video was watched.
class CourseLessonHeading extends StatelessWidget {
  final CourseLesson lesson;

  const CourseLessonHeading({super.key, required this.lesson});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(lesson.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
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
      ],
    );
  }
}
