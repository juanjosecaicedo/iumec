import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'opportunity_status_banner.dart';

class OpportunityEnrollBanners extends StatelessWidget {
  final bool requireApproval;
  final bool willWaitlist;

  const OpportunityEnrollBanners({
    super.key,
    required this.requireApproval,
    required this.willWaitlist,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (requireApproval)
          Padding(
            padding: EdgeInsets.only(bottom: LuminaFaithDesignSystem.spaceSm),
            child: OpportunityStatusBanner(
              icon: Icons.info_outline,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              message: 'Esta oportunidad requiere aprobación.',
            ),
          ),
        if (willWaitlist)
          Padding(
            padding: EdgeInsets.only(bottom: LuminaFaithDesignSystem.spaceSm),
            child: OpportunityStatusBanner(
              icon: Icons.hourglass_empty,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              message: 'Sin cupo: quedarás en lista de espera.',
            ),
          ),
      ],
    );
  }
}
