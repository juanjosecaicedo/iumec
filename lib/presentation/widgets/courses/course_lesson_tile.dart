import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/course.dart';

class CourseLessonTile extends StatelessWidget {
  final CourseLesson lesson;
  final bool isEnrolled;
  final bool isCompleted;
  final bool isCompleting;
  final VoidCallback onComplete;

  const CourseLessonTile({
    super.key,
    required this.lesson,
    required this.isEnrolled,
    required this.isCompleted,
    required this.isCompleting,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isCompleted
              ? LuminaFaithDesignSystem.primary
              : cs.surfaceContainerHighest,
          foregroundColor: isCompleted ? Colors.white : cs.onSurface,
          child: isCompleted
              ? const Icon(Icons.check, size: 18)
              : Text('${lesson.order}'),
        ),
        title: Text(
          lesson.name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: lesson.durationMinutes != null
            ? Text('${lesson.durationMinutes} min',
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant))
            : null,
        trailing: !isEnrolled
            ? null
            : isCompleted
                ? Text(context.tr('Completada'),
                    style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: LuminaFaithDesignSystem.primary))
                : isCompleting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : TextButton(
                        onPressed: onComplete,
                        child: Text(context.tr('Completar')),
                      ),
      ),
    );
  }
}
