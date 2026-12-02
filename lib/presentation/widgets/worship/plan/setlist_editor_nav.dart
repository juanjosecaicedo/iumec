import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection.dart';
import '../../../../domain/entities/worship_plan_detail.dart';
import '../../../providers/worship_plan_provider.dart';
import '../../../providers/worship_setlist_editor_provider.dart';
import '../../../screens/worship/worship_setlist_edit_screen.dart';

/// Opens the setlist editor; [editIndex] jumps straight to editing that moment.
Future<void> openSetlistEditor(
  BuildContext context,
  WorshipPlanDetail plan, {
  int? editIndex,
}) async {
  final plans = context.read<WorshipPlanProvider>();
  final editor = sl<WorshipSetlistEditorProvider>()..start(plan);
  final saved = await Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) =>
          WorshipSetlistEditScreen(editor: editor, editIndex: editIndex),
    ),
  );
  editor.dispose();
  if (saved is WorshipPlanDetail) plans.replace(saved);
}
