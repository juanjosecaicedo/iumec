import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/worship_setlist_editor_provider.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../../widgets/worship/plan/add_moment_sheet.dart';
import '../../widgets/worship/plan/setlist_edit_footer.dart';
import '../../widgets/worship/plan/setlist_edit_row.dart';

/// Reorder, remove and add songs or moments; saves the whole list at once.
/// Pops with the saved plan, or with nothing when the member leaves.
class WorshipSetlistEditScreen extends StatefulWidget {
  final WorshipSetlistEditorProvider editor;

  /// Opens the sheet of that moment right away (from the pencil of the list).
  final int? editIndex;
  const WorshipSetlistEditScreen({
    super.key,
    required this.editor,
    this.editIndex,
  });

  @override
  State<WorshipSetlistEditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<WorshipSetlistEditScreen> {
  WorshipSetlistEditorProvider get editor => widget.editor;

  @override
  void initState() {
    super.initState();
    final i = widget.editIndex;
    if (i == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && i < editor.items.length) {
        showAddMomentSheet(context, editor, editIndex: i);
      }
    });
  }

  Future<void> _save(BuildContext context) async {
    final plan = await editor.save();
    if (plan != null && context.mounted) Navigator.of(context).pop(plan);
  }

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
    value: editor,
    child: Consumer<WorshipSetlistEditorProvider>(
      builder: (context, e, _) => WorshipScaffold(
        appBar: AppBar(
          title: Text(context.tr('Editar setlist')),
          actions: [
            e.saving
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : TextButton(
                    onPressed: () => _save(context),
                    child: Text(context.tr('Guardar')),
                  ),
          ],
        ),
        body: ReorderableListView.builder(
          buildDefaultDragHandles: false,
          padding: const EdgeInsets.all(16),
          header: e.error == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    context.tr(e.error!),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
          footer: const SetlistEditFooter(),
          itemCount: e.items.length,
          onReorderItem: e.reorder,
          itemBuilder: (_, i) => SetlistEditRow(
            key: ObjectKey(e.items[i]),
            index: i,
            item: e.items[i],
          ),
        ),
      ),
    ),
  );
}
