import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/worship_ability.dart';
import '../../../domain/entities/worship_template.dart';
import '../../providers/worship_access_provider.dart';
import '../../providers/worship_templates_provider.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../../widgets/worship/organize/worship_organize_body.dart';
import '../../widgets/worship/templates/worship_template_tile.dart';
import '../../widgets/worship/templates/worship_template_use_flow.dart';
import '../../widgets/worship/templates/worship_templates_nav.dart';

/// The plan templates: use one, edit it, delete it or create a new one.
class WorshipTemplatesScreen extends StatefulWidget {
  const WorshipTemplatesScreen({super.key});

  @override
  State<WorshipTemplatesScreen> createState() => _State();
}

class _State extends State<WorshipTemplatesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<WorshipTemplatesProvider>().load();
    });
  }

  Future<void> _form([WorshipTemplate? template]) async {
    final p = context.read<WorshipTemplatesProvider>();
    if (await openWorshipTemplateForm(context, template) == true) p.load();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WorshipTemplatesProvider>();
    final access = context.watch<WorshipAccessProvider>();
    final manage = access.can(WorshipAbility.manageSettings);
    final schedule = access.can(WorshipAbility.schedule);
    return WorshipScaffold(
      appBar: AppBar(
        title: Text(context.tr('Plantillas')),
        actions: [
          if (manage)
            IconButton(
              tooltip: context.tr('Nueva plantilla'),
              icon: const Icon(Icons.add),
              onPressed: _form,
            ),
        ],
      ),
      body: WorshipOrganizeBody(
        loading: p.loading,
        error: p.error,
        isEmpty: p.templates.isEmpty,
        emptyIcon: Icons.dashboard_outlined,
        emptyTitle: 'Aún no hay plantillas',
        emptySubtitle: 'Crea una para programar cultos en un momento.',
        onRefresh: p.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            for (final t in p.templates)
              WorshipTemplateTile(
                template: t,
                onUse: schedule && !p.busy
                    ? () => useWorshipTemplate(context, t)
                    : null,
                onEdit: manage ? () => _form(t) : null,
                onDelete: manage && !p.busy
                    ? () => deleteWorshipTemplate(context, t)
                    : null,
              ),
          ],
        ),
      ),
    );
  }
}
