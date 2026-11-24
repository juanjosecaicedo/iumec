import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../../domain/entities/volunteer_opportunity.dart';
import '../../providers/my_volunteer_enrollments_provider.dart';
import '../../providers/volunteering_config_provider.dart';
import 'opportunity_enroll_banners.dart';
import 'opportunity_status_banner.dart';

import '../../../core/l10n/app_strings.dart';
class OpportunityEnrollSection extends StatelessWidget {
  final VolunteerOpportunity opportunity;
  final TextEditingController notesController;
  final VoidCallback onEnroll;
  final bool enrolling;

  const OpportunityEnrollSection({
    super.key,
    required this.opportunity,
    required this.notesController,
    required this.onEnroll,
    required this.enrolling,
  });

  @override
  Widget build(BuildContext context) {
    final config = context.watch<VolunteeringConfigProvider>().config;
    final enrollments = context.watch<MyVolunteerEnrollmentsProvider>();
    final existing = enrollments.items
        .where((e) => e.opportunityId == opportunity.id && e.isActive)
        .toList();
    if (existing.isNotEmpty) {
      return OpportunityStatusBanner(
        icon: Icons.check_circle_outline,
        color: Theme.of(context).colorScheme.primary,
        message:
            'Ya estás vinculado a esta oportunidad: '
            '${existing.first.statusLabel}.',
      );
    }

    final enforceCapacity = config?.enforceCapacity ?? true;
    final allowWaitlist = config?.allowWaitlist ?? false;
    final allowMultiple = config?.allowMultipleActivePerMember ?? true;
    String? disabledReason;
    if (enforceCapacity && opportunity.isFull && !allowWaitlist) {
      disabledReason = 'Cupo lleno.';
    } else if (!allowMultiple && enrollments.hasAnyActiveEnrollment) {
      disabledReason = 'Ya estás vinculado a otra oportunidad activa.';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OpportunityEnrollBanners(
          requireApproval: config?.requireApproval ?? false,
          willWaitlist: enforceCapacity && opportunity.isFull && allowWaitlist,
        ),
        TextField(
          controller: notesController,
          maxLines: 3,
          enabled: disabledReason == null,
          decoration: LuminaFaithDesignSystem.fieldDecoration(
            label: context.tr('Notas (opcional)'),
            hint: 'Cuéntanos algo más si lo deseas',
            icon: Icons.notes_outlined,
          ),
        ),
        const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
        if (disabledReason != null) ...[
          Text(
            disabledReason,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          const SizedBox(height: LuminaFaithDesignSystem.spaceXs),
        ],
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: (disabledReason != null || enrolling) ? null : onEnroll,
            child: enrolling
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(disabledReason ?? 'Vincularme'),
          ),
        ),
      ],
    );
  }
}
