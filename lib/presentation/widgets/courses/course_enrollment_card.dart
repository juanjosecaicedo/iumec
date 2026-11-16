import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/course.dart';
import 'course_level_badge.dart';

class CourseEnrollmentCard extends StatelessWidget {
  final CourseEnrollment enrollment;
  final VoidCallback onOpenCourse;
  final VoidCallback? onOpenCertificate;

  const CourseEnrollmentCard({
    super.key,
    required this.enrollment,
    required this.onOpenCourse,
    this.onOpenCertificate,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: InkWell(
        onTap: onOpenCourse,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CourseLevelBadge(level: enrollment.courseLevel),
                  const Spacer(),
                  Text(
                    '${enrollment.progress}%',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: LuminaFaithDesignSystem.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                enrollment.courseName,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: (enrollment.progress.clamp(0, 100)) / 100,
                  minHeight: 7,
                  color: LuminaFaithDesignSystem.primary,
                  backgroundColor: cs.surfaceContainerHighest,
                ),
              ),
              if (enrollment.certificate != null &&
                  onOpenCertificate != null) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    onPressed: onOpenCertificate,
                    icon: const Icon(Icons.workspace_premium_outlined, size: 16),
                    label: Text(context.tr('Ver Certificado')),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
