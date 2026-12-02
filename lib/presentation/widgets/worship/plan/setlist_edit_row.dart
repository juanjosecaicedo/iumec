import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_setlist_item.dart';
import '../../../providers/worship_setlist_editor_provider.dart';
import 'add_moment_sheet.dart';
import 'pick_key_sheet.dart';
import 'pick_lead_sheet.dart';

/// One draggable item of the editor, with its key and singer pickers.
class SetlistEditRow extends StatelessWidget {
  final int index;
  final WorshipSetlistItem item;
  const SetlistEditRow({super.key, required this.index, required this.item});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final editor = context.read<WorshipSetlistEditorProvider>();
    final error = editor.errorFor(index);
    void edit() => showAddMomentSheet(context, editor, editIndex: index);
    final leadLabel =
        item.leadName ??
        context.tr(item.isSong ? 'Quién canta' : 'Quién lo lleva');
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: error == null ? cs.outlineVariant : cs.error),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ReorderableDragStartListener(
            index: index,
            child: SizedBox.square(
              dimension: 44,
              child: Icon(Icons.drag_indicator, color: cs.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: item.isSong ? null : edit,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      '${index + 1}. ${item.title}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    if (item.isSong && item.key != null)
                      ActionChip(
                        label: Text('${context.tr('Tono')}: ${item.key}'),
                        onPressed: () =>
                            showPickKeySheet(context, editor, index),
                      ),
                    ActionChip(
                      label: Text(leadLabel),
                      onPressed: () =>
                          showPickLeadSheet(context, editor, index),
                    ),
                  ],
                ),
                if (error != null)
                  Text(error, style: TextStyle(fontSize: 12, color: cs.error)),
              ],
            ),
          ),
          if (!item.isSong)
            IconButton(
              tooltip: context.tr('Editar momento'),
              onPressed: edit,
              icon: const Icon(Icons.edit_outlined),
            ),
          IconButton(
            tooltip: context.tr('Quitar'),
            onPressed: () => editor.remove(index),
            icon: Icon(Icons.delete_outline, color: cs.error),
          ),
        ],
      ),
    );
  }
}
