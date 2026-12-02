import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_plan_detail.dart';
import '../../../providers/worship_plan_provider.dart';
import '../../prayer_requests/prayer_empty_error_view.dart';
import 'plan_key_note.dart';
import 'plan_setlist_row.dart';
import 'plan_setlist_summary.dart';
import 'setlist_editor_nav.dart';

/// The numbered songs and moments of the service.
class PlanSetlistTab extends StatelessWidget {
  final WorshipPlanDetail plan;
  const PlanSetlistTab({super.key, required this.plan});

  @override
  Widget build(BuildContext context) {
    final items = plan.setlist;
    return Column(
      children: [
        PlanSetlistSummary(plan: plan),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<WorshipPlanProvider>().load(
              plan.id,
              refresh: true,
            ),
            child: items.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      PrayerEmptyOrErrorView(
                        icon: Icons.queue_music_outlined,
                        title: context.tr('Aún no hay canciones en el setlist'),
                        subtitle: context.tr(
                          'Aquí verás el orden del servicio.',
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: items.length + (plan.hasOverriddenKey ? 1 : 0),
                    itemBuilder: (_, i) => i >= items.length
                        ? const PlanKeyNote()
                        : PlanSetlistRow(
                            index: i + 1,
                            item: items[i],
                            onEdit: plan.canEditSetlist && !items[i].isSong
                                ? () => openSetlistEditor(
                                    context,
                                    plan,
                                    editIndex: i,
                                  )
                                : null,
                          ),
                  ),
          ),
        ),
      ],
    );
  }
}
