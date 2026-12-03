import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/worship_organizer.dart';
import '../../providers/worship_organizers_provider.dart';
import '../../providers/worship_settings_provider.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../../widgets/worship/organize/worship_add_bar.dart';
import '../../widgets/worship/organize/worship_confirm_dialog.dart';
import '../../widgets/worship/organize/worship_member_picker_sheet.dart';
import '../../widgets/worship/organize/worship_organize_body.dart';
import '../../widgets/worship/organize/worship_organizers_list.dart';
import '../../widgets/worship/organize/worship_role_picker_sheet.dart';

/// Who directs the ministry, who schedules and who edits songs.
class WorshipOrganizeOrganizersScreen extends StatefulWidget {
  final int? currentMemberId;
  const WorshipOrganizeOrganizersScreen({super.key, this.currentMemberId});

  @override
  State<WorshipOrganizeOrganizersScreen> createState() => _State();
}

class _State extends State<WorshipOrganizeOrganizersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<WorshipOrganizersProvider>().load();
      context.read<WorshipSettingsProvider>().loadGroups();
    });
  }

  Future<void> _add([WorshipOrganizerRole? preset]) async {
    final organizers = context.read<WorshipOrganizersProvider>();
    final role = preset ?? await showWorshipRolePicker(context);
    if (role == null || !mounted) return;
    final taken = organizers.byRole(role).map((o) => o.memberId).toSet();
    final groups = context.read<WorshipSettingsProvider>().groups;
    final id = await showWorshipMemberPicker(context, groups, excluded: taken);
    if (id == null) return;
    await organizers.add(id, role);
    if (mounted) showWorshipMessage(context, organizers.actionError);
  }

  Future<void> _remove(WorshipOrganizer o) async {
    final organizers = context.read<WorshipOrganizersProvider>();
    final ok = await showWorshipConfirm(
      context,
      title: 'Quitar organizador',
      message: 'La persona dejará de tener este rol.',
      confirmLabel: 'Quitar',
      destructive: true,
    );
    if (!ok) return;
    await organizers.remove(o);
    if (mounted) showWorshipMessage(context, organizers.actionError);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WorshipOrganizersProvider>();
    return WorshipScaffold(
      appBar: AppBar(title: Text(context.tr('Organizadores'))),
      body: WorshipOrganizeBody(
        loading: p.loading,
        error: p.error,
        isEmpty: p.organizers.isEmpty,
        showEmptyView: false,
        emptyIcon: Icons.how_to_reg_outlined,
        emptyTitle: '',
        emptySubtitle: '',
        onRefresh: p.load,
        child: WorshipOrganizersList(
          provider: p,
          currentMemberId: widget.currentMemberId,
          onAdd: _add,
          onRemove: _remove,
        ),
      ),
      bottomNavigationBar: WorshipAddBar(
        label: 'Agregar organizador',
        onPressed: p.busy ? null : _add,
      ),
    );
  }
}
