import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/course.dart';
import 'course_level_badge.dart';

class CourseDetailHeader extends StatelessWidget {
  final Course course;
  final bool submitting;
  final VoidCallback onEnroll;
  final VoidCallback? onViewCertificate;

  const CourseDetailHeader({
    super.key,
    required this.course,
    required this.submitting,
    required this.onEnroll,
    this.onViewCertificate,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CourseLevelBadge(level: course.level),
            const SizedBox(height: 8),
            Text(
              course.name,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            if (course.description?.isNotEmpty ?? false) ...[
              const SizedBox(height: 6),
              Text(
                course.description!,
                style: TextStyle(fontSize: 13.5, color: cs.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: 12),
            if (course.isEnrolled) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(context.tr('Tu progreso'),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text('${course.progressPercentage}%',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: LuminaFaithDesignSystem.primary)),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: (course.progressPercentage.clamp(0, 100)) / 100,
                  minHeight: 8,
                  color: LuminaFaithDesignSystem.primary,
                ),
              ),
              if (course.certificate != null && onViewCertificate != null) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: LuminaFaithDesignSystem.primary),
                    onPressed: onViewCertificate,
                    icon: const Icon(Icons.workspace_premium_outlined),
                    label: Text(context.tr('Ver Certificado')),
                  ),
                ),
              ],
            ] else
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: LuminaFaithDesignSystem.primary),
                  onPressed: submitting ? null : onEnroll,
                  child: Text(context.tr('Inscribirme en este curso')),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
