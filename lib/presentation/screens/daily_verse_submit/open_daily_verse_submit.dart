import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../domain/entities/daily_verse_my_assignment.dart';
import '../../providers/daily_verse_assignment_provider.dart';
import '../../providers/daily_verse_submit_provider.dart';
import 'daily_verse_submit_screen.dart';

/// Opens the three-step form for [assignment]. When it closes, the card and
/// the publications are checked again, so a change made elsewhere shows up.
Future<void> openDailyVerseSubmit(
  BuildContext context,
  DailyVerseMyAssignment assignment,
  DailyVerseConfig config, {
  VoidCallback? onClosed,
}) async {
  final assignments = context.read<DailyVerseAssignmentProvider>();
  await Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider(
        create: (_) => sl<DailyVerseSubmitProvider>()..start(assignment, config),
        child: const DailyVerseSubmitScreen(),
      ),
    ),
  );
  await assignments.refresh();
  onClosed?.call();
}
