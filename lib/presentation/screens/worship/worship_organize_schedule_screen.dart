import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/worship_schedule_editor_provider.dart';
import '../../widgets/worship/common/worship_badge.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../../widgets/worship/organize/worship_organize_body.dart';
import '../../widgets/worship/organize/worship_publish_bar.dart';
import '../../widgets/worship/organize/worship_schedule_slots.dart';

/// Where the scheduler puts people on a plan (the mockup "Programar personas").
class WorshipOrganizeScheduleScreen extends StatelessWidget {
  const WorshipOrganizeScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final editor = context.watch<WorshipScheduleEditorProvider>();
    final plan = editor.plan;
    return WorshipScaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: context.tr('Cerrar'),
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(context.tr('Programar personas')),
        actions: [
          if (plan != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: WorshipBadge(
                  context.tr(plan.isDraft ? 'Borrador' : 'Publicada'),
                  tone: plan.isDraft
                      ? WorshipTone.neutral
                      : WorshipTone.positive,
                ),
              ),
            ),
        ],
      ),
      body: WorshipOrganizeBody(
        loading: editor.loading,
        error: editor.error,
        isEmpty: plan == null,
        emptyIcon: Icons.event_busy_outlined,
        emptyTitle: 'No se encontró la programación',
        emptySubtitle: 'Vuelve atrás e intenta de nuevo.',
        onRefresh: editor.reload,
        child: plan == null
            ? const SizedBox.shrink()
            : WorshipScheduleSlots(editor: editor),
      ),
      bottomNavigationBar: plan == null
          ? null
          : WorshipPublishBar(editor: editor),
    );
  }
}
