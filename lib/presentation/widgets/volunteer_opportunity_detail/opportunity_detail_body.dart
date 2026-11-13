import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/volunteer_opportunity.dart';
import '../volunteer_opportunity_card.dart';
import 'opportunity_enroll_section.dart';
import 'opportunity_info_chip.dart';
import 'opportunity_skills_and_description.dart';

import '../../../core/l10n/app_strings.dart';
PreferredSizeWidget buildOpportunityDetailAppBar(BuildContext context) => AppBar(
  backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
  elevation: 0,
  scrolledUnderElevation: 0,
  title: Text(
    context.tr('Detalle de oportunidad'),
    style: Theme.of(context).textTheme.headlineSmall!.copyWith(
      fontWeight: FontWeight.bold,
    ),
  ),
  bottom: PreferredSize(
    preferredSize: const Size.fromHeight(1),
    child: Divider(height: 1, color: Theme.of(context).colorScheme.outlineVariant),
  ),
);

class OpportunityDetailBody extends StatelessWidget {
  final VolunteerOpportunity opportunity;
  final TextEditingController notesController;
  final VoidCallback onEnroll;
  final bool enrolling;

  const OpportunityDetailBody({
    super.key,
    required this.opportunity,
    required this.notesController,
    required this.onEnroll,
    required this.enrolling,
  });

  String _formatDateRange() {
    if (opportunity.startDate == null) return 'Sin fecha';
    final start = VolunteerOpportunityCard.formatDate(opportunity.startDate!);
    if (opportunity.endDate == null) return start;
    return '$start - ${VolunteerOpportunityCard.formatDate(opportunity.endDate!)}';
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            opportunity.title,
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
          Wrap(
            spacing: LuminaFaithDesignSystem.spaceXs,
            runSpacing: LuminaFaithDesignSystem.spaceXs,
            children: [
              OpportunityInfoChip(
                icon: Icons.event_outlined,
                label: _formatDateRange(),
              ),
              if (opportunity.timeCommitment != null)
                OpportunityInfoChip(
                  icon: Icons.access_time,
                  label: opportunity.timeCommitment!,
                ),
              OpportunityInfoChip(
                icon: Icons.groups_outlined,
                label: opportunity.isFull
                    ? 'Cupo lleno'
                    : '${opportunity.spotsRemaining} de '
                          '${opportunity.volunteersNeeded} cupos',
              ),
            ],
          ),
          OpportunitySkillsAndDescription(opportunity: opportunity),
          const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
          OpportunityEnrollSection(
            opportunity: opportunity,
            notesController: notesController,
            onEnroll: onEnroll,
            enrolling: enrolling,
          ),
        ],
      ),
    );
  }
}
