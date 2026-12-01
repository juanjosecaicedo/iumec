import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/course.dart';

class CourseLessonTile extends StatelessWidget {
  final CourseLesson lesson;
  final bool isEnrolled;
  final bool isCompleted;
  final bool isCompleting;
  final VoidCallback onComplete;
  final VoidCallback? onTap;

  const CourseLessonTile({
    super.key,
    required this.lesson,
    required this.isEnrolled,
    required this.isCompleted,
    required this.isCompleting,
    required this.onComplete,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hasThumb = lesson.thumbnailUrl != null && lesson.thumbnailUrl!.isNotEmpty;
    final metaParts = <String>[
      if (lesson.durationMinutes != null) '${lesson.durationMinutes} min',
      if (lesson.hasVideo) context.tr('Video'),
      if (lesson.resources.isNotEmpty) '${lesson.resources.length} ${context.tr('recursos')}',
      if (lesson.assessment != null)
        lesson.assessment!.passed ? context.tr('Evaluación aprobada') : context.tr('Con evaluación'),
      if (lesson.commentsCount > 0) '${lesson.commentsCount} ${context.tr('comentarios')}',
    ];

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: ListTile(
        onTap: isEnrolled ? onTap : null,
        leading: hasThumb
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 56,
                  height: 40,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(imageUrl: lesson.thumbnailUrl!, fit: BoxFit.cover),
                      if (isCompleted)
                        Container(
                          color: Colors.black45,
                          child: const Icon(Icons.check_circle, color: Colors.white, size: 18),
                        ),
                    ],
                  ),
                ),
              )
            : CircleAvatar(
                backgroundColor: isCompleted ? cs.primaryContainer : cs.surfaceContainerHighest,
                foregroundColor: isCompleted ? cs.primary : cs.onSurface,
                child: isCompleted ? const Icon(Icons.check, size: 18) : Text('${lesson.order}'),
              ),
        title: Text(lesson.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: metaParts.isNotEmpty
            ? Text(metaParts.join(' • '), style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant))
            : null,
        trailing: !isEnrolled
            ? const Icon(Icons.lock_outline, size: 18)
            : isCompleted
                ? Text(context.tr('Completada'), style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold))
                : isCompleting
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : TextButton(onPressed: onComplete, child: Text(context.tr('Completar'))),
      ),
    );
  }
}
