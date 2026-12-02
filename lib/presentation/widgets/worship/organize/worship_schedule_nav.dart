import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection.dart';
import '../../../../domain/entities/worship_plan_summary.dart';
import '../../../providers/worship_schedule_editor_provider.dart';
import '../../../providers/worship_scheduling_provider.dart';
import '../../../screens/worship/worship_organize_schedule_screen.dart';
import 'worship_source_sheet.dart';

/// Opens the editor of one plan with its own state.
Future<void> openWorshipScheduleEditor(BuildContext context, int planId) =>
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => sl<WorshipScheduleEditorProvider>()..load(planId),
          child: const WorshipOrganizeScheduleScreen(),
        ),
      ),
    );

/// Picks something pending and creates its draft; null if none was chosen.
Future<WorshipPlanSummary?> chooseAndCreateWorshipPlan(
  BuildContext context,
  WorshipSchedulingProvider provider,
) async {
  final source = await showWorshipSourceSheet(context, provider.sources);
  return source == null ? null : provider.create(source);
}
