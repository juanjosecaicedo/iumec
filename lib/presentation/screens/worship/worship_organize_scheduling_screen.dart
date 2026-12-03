import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/worship_scheduling_provider.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../../widgets/worship/organize/worship_confirm_dialog.dart';
import '../../widgets/worship/organize/worship_organize_body.dart';
import '../../widgets/worship/organize/worship_plan_row.dart';
import '../../widgets/worship/organize/worship_schedule_nav.dart';

/// Plans the scheduler can edit, and a way to start one from what is pending.
class WorshipOrganizeSchedulingScreen extends StatefulWidget {
  const WorshipOrganizeSchedulingScreen({super.key});

  @override
  State<WorshipOrganizeSchedulingScreen> createState() => _State();
}

class _State extends State<WorshipOrganizeSchedulingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<WorshipSchedulingProvider>().load();
    });
  }

  Future<void> _create() async {
    final provider = context.read<WorshipSchedulingProvider>();
    final plan = await chooseAndCreateWorshipPlan(context, provider);
    if (!mounted) return;
    showWorshipMessage(context, provider.actionError);
    if (plan != null) {
      await openWorshipScheduleEditor(context, plan.id);
      if (mounted) provider.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WorshipSchedulingProvider>();
    return WorshipScaffold(
      appBar: AppBar(title: Text(context.tr('Servicios y eventos'))),
      body: WorshipOrganizeBody(
        loading: p.loading,
        error: p.error,
        isEmpty: p.plans.isEmpty,
        emptyIcon: Icons.event_note_outlined,
        emptyTitle: 'Aún no hay programaciones',
        emptySubtitle: 'Crea una con lo que está pendiente por programar.',
        onRefresh: p.load,
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: p.plans.length,
          separatorBuilder: (_, _) => Divider(
            height: 1,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          itemBuilder: (_, i) => WorshipPlanRow(
            plan: p.plans[i],
            onTap: () async {
              await openWorshipScheduleEditor(context, p.plans[i].id);
              if (mounted) p.load();
            },
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: p.creating ? null : _create,
              icon: const Icon(Icons.add),
              label: Text(context.tr('Nueva programación')),
            ),
          ),
        ),
      ),
    );
  }
}
