import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/worship_group.dart';
import '../../providers/worship_settings_provider.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../../widgets/worship/organize/worship_confirm_dialog.dart';
import '../../widgets/worship/organize/worship_group_row.dart';
import '../../widgets/worship/organize/worship_organize_body.dart';
import '../../widgets/worship/organize/worship_team_picker_sheet.dart';

/// The church teams that serve in worship.
class WorshipOrganizeGroupsScreen extends StatefulWidget {
  const WorshipOrganizeGroupsScreen({super.key});

  @override
  State<WorshipOrganizeGroupsScreen> createState() => _State();
}

class _State extends State<WorshipOrganizeGroupsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<WorshipSettingsProvider>().loadGroups();
    });
  }

  Future<void> _add() async {
    final p = context.read<WorshipSettingsProvider>();
    await p.loadAvailableTeams();
    if (!mounted) return;
    if (p.actionError != null) {
      showWorshipMessage(context, p.actionError);
      return;
    }
    final id = await showWorshipTeamPicker(context, p.availableTeams);
    if (id == null) return;
    await p.addGroup(id);
    if (mounted) showWorshipMessage(context, p.actionError);
  }

  Future<void> _remove(WorshipGroup group) async {
    final p = context.read<WorshipSettingsProvider>();
    final ok = await showWorshipConfirm(
      context,
      title: 'Quitar grupo de alabanza',
      message:
          'El equipo no se elimina; solo deja de poder programarse en alabanza.',
      confirmLabel: 'Quitar',
      destructive: true,
    );
    if (!ok) return;
    await p.removeGroup(group);
    if (mounted) showWorshipMessage(context, p.actionError);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WorshipSettingsProvider>();
    return WorshipScaffold(
      appBar: AppBar(title: Text(context.tr('Grupos de alabanza'))),
      body: WorshipOrganizeBody(
        loading: p.loading,
        error: p.error,
        isEmpty: p.groups.isEmpty,
        emptyIcon: Icons.groups_outlined,
        emptyTitle: 'Aún no hay grupos de alabanza',
        emptySubtitle:
            'Agrega un equipo de la iglesia para poder programar a sus integrantes.',
        onRefresh: p.loadGroups,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            for (final g in p.groups)
              WorshipGroupRow(group: g, onRemove: () => _remove(g)),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: p.busy ? null : _add,
              icon: const Icon(Icons.add),
              label: Text(context.tr('Agregar grupo')),
            ),
          ),
        ),
      ),
    );
  }
}
