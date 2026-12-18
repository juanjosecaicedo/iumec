import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../screens/worship/worship_plan_detail_screen.dart';

/// From a service's chat to its schedule.
class PlanLinkButton extends StatelessWidget {
  final int planId;

  const PlanLinkButton(this.planId, {super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.tr('Ver la programación'),
    icon: const Icon(Icons.calendar_today_outlined),
    onPressed: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WorshipPlanDetailScreen(planId: planId),
      ),
    ),
  );
}
