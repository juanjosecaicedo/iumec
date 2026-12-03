import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_plan_provider.dart';
import '../../prayer_requests/prayer_empty_error_view.dart';
import '../common/worship_responsive.dart';
import 'plan_detail_content.dart';

/// Loading, error and loaded states of the plan detail.
class PlanDetailView extends StatelessWidget {
  final int planId;
  const PlanDetailView({super.key, required this.planId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorshipPlanProvider>();
    final plan = provider.plan;
    if (plan != null && plan.id == planId) {
      return PlanDetailContent(plan: plan);
    }
    return WorshipScaffold(
      appBar: AppBar(title: Text(context.tr('Programación'))),
      body: provider.error != null
          ? PrayerEmptyOrErrorView(
              icon: Icons.error_outline,
              title: context.tr('No se pudo cargar'),
              subtitle: context.tr(provider.error!),
              actionLabel: 'Reintentar',
              onAction: () => provider.load(planId),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
