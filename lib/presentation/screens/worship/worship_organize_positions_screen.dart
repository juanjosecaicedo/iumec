import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/worship_position.dart';
import '../../providers/worship_settings_provider.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../../widgets/worship/organize/worship_confirm_dialog.dart';
import '../../widgets/worship/organize/worship_organize_body.dart';
import '../../widgets/worship/organize/worship_position_form_sheet.dart';
import '../../widgets/worship/organize/worship_position_rows.dart';

/// The roles people play in a service (voice, keys, drums...).
class WorshipOrganizePositionsScreen extends StatefulWidget {
  const WorshipOrganizePositionsScreen({super.key});

  @override
  State<WorshipOrganizePositionsScreen> createState() => _State();
}

class _State extends State<WorshipOrganizePositionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<WorshipSettingsProvider>().loadPositions();
    });
  }

  Future<void> _edit([WorshipPosition? position]) {
    final p = context.read<WorshipSettingsProvider>();
    return showWorshipPositionForm(
      context,
      position: position,
      sections: p.sections,
      onSave: (name, leads, section) async {
        final ok = await p.savePosition(
          id: position?.id,
          name: name,
          leadsWorship: leads,
          groupName: section,
        );
        return ok ? null : p.actionError;
      },
    );
  }

  Future<void> _delete(WorshipPosition position) async {
    final p = context.read<WorshipSettingsProvider>();
    final ok = await showWorshipConfirm(
      context,
      title: 'Eliminar posición',
      message: 'Si ya se usó en una programación, no se podrá eliminar.',
      confirmLabel: 'Eliminar',
      destructive: true,
    );
    if (ok) await p.deletePosition(position);
    if (ok && mounted) showWorshipMessage(context, p.actionError);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WorshipSettingsProvider>();
    return WorshipScaffold(
      appBar: AppBar(title: Text(context.tr('Posiciones'))),
      body: WorshipOrganizeBody(
        loading: p.loading,
        error: p.error,
        isEmpty: p.positions.isEmpty,
        emptyIcon: Icons.mic_none,
        emptyTitle: 'Aún no hay posiciones',
        emptySubtitle: 'Crea posiciones como voz principal, teclado o batería.',
        onRefresh: p.loadPositions,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: worshipPositionRows(
            context,
            p.positions,
            onEdit: _edit,
            onDelete: _delete,
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: p.busy ? null : _edit,
              icon: const Icon(Icons.add),
              label: Text(context.tr('Nueva posición')),
            ),
          ),
        ),
      ),
    );
  }
}
