import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/volunteer_enrollment.dart';
import '../volunteer_opportunity_card.dart';
import '../volunteer_opportunity_detail/opportunity_info_chip.dart';
import 'enrollment_cancel_section.dart';
import 'enrollment_card_header.dart';
import 'enrollment_skill_chips.dart';

class EnrollmentCard extends StatelessWidget {
  final VolunteerEnrollment enrollment;
  final bool cancelling;
  final VoidCallback onCancel;

  const EnrollmentCard({
    super.key,
    required this.enrollment,
    required this.cancelling,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final o = enrollment.opportunity;

    return Container(
      margin: const EdgeInsets.only(bottom: LuminaFaithDesignSystem.spaceSm),
      padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EnrollmentCardHeader(enrollment: enrollment),
          if (o != null) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: LuminaFaithDesignSystem.spaceXs,
              runSpacing: LuminaFaithDesignSystem.spaceXs,
              children: [
                OpportunityInfoChip(
                  icon: Icons.event_outlined,
                  label: o.startDate != null
                      ? (o.endDate != null
                            ? '${VolunteerOpportunityCard.formatDate(o.startDate!)} - ${VolunteerOpportunityCard.formatDate(o.endDate!)}'
                            : VolunteerOpportunityCard.formatDate(o.startDate!))
                      : 'Sin fecha',
                ),
                OpportunityInfoChip(
                  icon: Icons.groups_outlined,
                  label: '${o.volunteersNeeded} voluntarios',
                ),
              ],
            ),
            if (o.requiredSkills.isNotEmpty) ...[
              const SizedBox(height: 16),
              EnrollmentSkillChips(skills: o.requiredSkills),
            ] else
              const SizedBox(height: 8),
          ],
          if (enrollment.rejectionReason != null) ...[
            const SizedBox(height: 6),
            Text(
              enrollment.rejectionReason!,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
          if (enrollment.notes?.isNotEmpty ?? false) ...[
            const SizedBox(height: 6),
            Text(
              enrollment.notes!,
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (enrollment.isCancellable) ...[
            const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
            EnrollmentCancelSection(
              enrollment: enrollment,
              cancelling: cancelling,
              onCancel: onCancel,
            ),
          ],
        ],
      ),
    );
  }
}
