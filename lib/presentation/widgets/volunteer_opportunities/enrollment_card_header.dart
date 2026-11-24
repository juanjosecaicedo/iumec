import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/volunteer_enrollment.dart';

class EnrollmentCardHeader extends StatelessWidget {
  final VolunteerEnrollment enrollment;

  const EnrollmentCardHeader({super.key, required this.enrollment});

  (Color, Color) get _statusColors => switch (enrollment.status) {
    VolunteerEnrollmentStatus.pending => (
      LuminaFaithDesignSystem.surfaceMuted,
      LuminaFaithDesignSystem.textPrimary,
    ),
    VolunteerEnrollmentStatus.approved => (
      LuminaFaithDesignSystem.surfaceMuted,
      LuminaFaithDesignSystem.textPrimary,
    ),
    VolunteerEnrollmentStatus.waitlisted => (
      LuminaFaithDesignSystem.surfaceMuted,
      LuminaFaithDesignSystem.textPrimary,
    ),
    VolunteerEnrollmentStatus.completed => (
      LuminaFaithDesignSystem.activeFill,
      LuminaFaithDesignSystem.primary,
    ),
    VolunteerEnrollmentStatus.withdrawn => (
      LuminaFaithDesignSystem.surfaceMuted,
      LuminaFaithDesignSystem.textSecondary,
    ),
    VolunteerEnrollmentStatus.rejected => (
      LuminaFaithDesignSystem.errorFill,
      LuminaFaithDesignSystem.error,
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
