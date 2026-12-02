import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../domain/entities/worship_position.dart';
import '../../../providers/worship_schedule_editor_provider.dart';
import 'worship_person_sheet.dart';

/// Chooses who serves in [position]; asks before scheduling over a conflict.
Future<void> showWorshipPersonSheet(
  BuildContext context,
  WorshipScheduleEditorProvider editor,
  WorshipPosition position,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => ChangeNotifierProvider.value(
    value: editor,
    child: WorshipPersonSheet(position: position),
  ),
);
