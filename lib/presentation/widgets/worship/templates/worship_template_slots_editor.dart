import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_template_form_provider.dart';
import '../common/worship_avatar.dart';
import 'worship_template_slot_sheet.dart';

/// The positions of the template and the person chosen for each, if any.
class WorshipTemplateSlotsEditor extends StatelessWidget {
  const WorshipTemplateSlotsEditor({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WorshipTemplateFormProvider>();
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, s) in p.slots.indexed)
          ListTile(
            minTileHeight: 56,
            contentPadding: EdgeInsets.zero,
            leading: WorshipAvatar(s.fullName ?? s.positionName),
            title: Text(s.positionName),
            subtitle: Text(
              s.fullName ?? context.tr('Sin persona (se elige al programar)'),
            ),
            trailing: IconButton(
              tooltip: '${context.tr('Quitar')} ${s.positionName}',
              icon: Icon(Icons.close, color: cs.onSurfaceVariant),
              onPressed: () => p.removeSlot(i),
            ),
          ),
        OutlinedButton.icon(
          onPressed: () => addWorshipSlot(context),
          icon: const Icon(Icons.add),
          label: Text(context.tr('Agregar puesto')),
        ),
      ],
    );
  }
}
