import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/volunteer_enrollment.dart';

class EnrollmentCardHeader extends StatelessWidget {
  final VolunteerEnrollment enrollment;

  const EnrollmentCardHeader({super.key, required this.enrollment});

  (Color, Color) get _statusColors => switch (enrollment.status) {
    VolunteerEnrollmentStatus.pending => (
      const Color(0xFFFEF3C7),
      const Color(0xFF92400E),
    ),
    VolunteerEnrollmentStatus.approved => (
      const Color(0xFFDBEAFE),
      const Color(0xFF1E40AF),
    ),
    VolunteerEnrollmentStatus.waitlisted => (
      const Color(0xFFEDE9FE),
      const Color(0xFF5B21B6),
    ),
    VolunteerEnrollmentStatus.completed => (
      const Color(0xFFDCFCE7),
      const Color(0xFF166534),
    ),
    VolunteerEnrollmentStatus.withdrawn => (
      const Color(0xFFF3F4F6),
      const Color(0xFF6B7280),
    ),
    VolunteerEnrollmentStatus.rejected => (
      const Color(0xFFFEE2E2),
      const Color(0xFF991B1B),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final (lightBg, lightFg) = _statusColors;
    final bg = LuminaFaithDesignSystem.adaptiveTintedBg(
      context,
      lightFg,
      lightBg: lightBg,
    );
    final fg = LuminaFaithDesignSystem.adaptiveAccent(context, lightFg);
    final title =
        enrollment.opportunity?.title ?? 'Vinculación #${enrollment.id}';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(
              LuminaFaithDesignSystem.radiusFull,
            ),
          ),
          child: Text(
            enrollment.statusLabel,
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
