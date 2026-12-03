import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_plan_detail.dart';
import '../chat/plan_chat_tab.dart';
import '../common/worship_badge.dart';
import '../common/worship_responsive.dart';
import 'plan_header.dart';
import 'plan_menu_button.dart';
import 'plan_respond_bar.dart';
import 'plan_setlist_tab.dart';
import 'plan_team_tab.dart';

/// App bar, summary, tabs and their bodies for a loaded plan.
class PlanDetailContent extends StatelessWidget {
  final WorshipPlanDetail plan;
  const PlanDetailContent({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DefaultTabController(
      length: 3,
      child: WorshipScaffold(
        appBar: AppBar(
          title: Text(plan.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            WorshipBadge(
              context.tr(plan.isPublished ? 'Publicada' : 'Borrador'),
              tone: plan.isPublished
                  ? WorshipTone.positive
                  : WorshipTone.neutral,
            ),
            PlanMenuButton(plan: plan),
            const SizedBox(width: 8),
          ],
        ),
        body: Column(
          children: [
            PlanHeader(plan: plan),
            PlanRespondBar(plan: plan),
            TabBar(
              labelColor: cs.primary,
              unselectedLabelColor: cs.onSurfaceVariant,
              indicatorColor: cs.primary,
              dividerColor: cs.outlineVariant,
              tabs: [
                Tab(text: context.tr('Equipo')),
                Tab(text: '${context.tr('Setlist')} · ${plan.setlist.length}'),
                Tab(text: context.tr('Chat')),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  PlanTeamTab(plan: plan),
                  PlanSetlistTab(plan: plan),
                  PlanChatTab(planId: plan.id, title: plan.title),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
