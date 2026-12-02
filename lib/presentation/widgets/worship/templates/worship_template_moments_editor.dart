import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_template_form_provider.dart';
import 'worship_template_moment_sheet.dart';

/// The ordered moments of the template; drag a row to reorder it.
class WorshipTemplateMomentsEditor extends StatelessWidget {
  const WorshipTemplateMomentsEditor({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WorshipTemplateFormProvider>();
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ReorderableListView(
          shrinkWrap: true,
          buildDefaultDragHandles: false,
          physics: const NeverScrollableScrollPhysics(),
          onReorderItem: p.reorderMoment,
          children: [
            for (final (i, m) in p.moments.indexed)
              ListTile(
                key: ObjectKey(m),
                minTileHeight: 56,
                contentPadding: EdgeInsets.zero,
                title: Text(m.title),
                subtitle: m.durationMinutes == null
                    ? null
                    : Text('${m.durationMinutes} min'),
                onTap: () => editWorshipMoment(context, index: i),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: '${context.tr('Quitar')} ${m.title}',
                      icon: Icon(Icons.close, color: cs.onSurfaceVariant),
                      onPressed: () => p.removeMoment(i),
                    ),
                    ReorderableDragStartListener(
                      index: i,
                      child: Icon(
                        Icons.drag_handle,
                        semanticLabel: context.tr('Reordenar'),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        OutlinedButton.icon(
          onPressed: () => editWorshipMoment(context),
          icon: const Icon(Icons.add),
          label: Text(context.tr('Agregar momento')),
        ),
      ],
    );
  }
}
