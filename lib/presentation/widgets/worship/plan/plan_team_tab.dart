import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_plan_detail.dart';
import '../../../providers/worship_plan_provider.dart';
import '../../prayer_requests/prayer_empty_error_view.dart';
import '../common/worship_section_label.dart';
import 'plan_assignment_row.dart';
import 'plan_team_groups.dart';

/// The people of the plan, grouped by section (Voz, Banda…).
class PlanTeamTab extends StatelessWidget {
  final WorshipPlanDetail plan;
  const PlanTeamTab({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    Future<void> refresh() =>
        context.read<WorshipPlanProvider>().load(plan.id, refresh: true);
    if (plan.assignments.isEmpty) {
      return RefreshIndicator(
        onRefresh: refresh,
        child: LayoutBuilder(
          builder: (_, box) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: box.maxHeight,
              child: PrayerEmptyOrErrorView(
                icon: Icons.groups_outlined,
                title: context.tr('Aún no hay personas programadas'),
                subtitle: context.tr(
                  'Cuando programen al equipo, aparecerá aquí.',
                ),
              ),
            ),
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final e in groupPlanTeam(plan.assignments)) ...[
            WorshipSectionLabel(e.key ?? 'Otros'),
            for (final a in e.value) PlanAssignmentRow(assignment: a),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
