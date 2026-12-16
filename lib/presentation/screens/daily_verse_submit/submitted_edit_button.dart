import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_verse_assignment_provider.dart';
import 'open_daily_verse_submit.dart';

/// Opens the form again with what was just sent, when editing is allowed.
class SubmittedEditButton extends StatelessWidget {
  const SubmittedEditButton({super.key});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      onPressed: () async {
        final assignments = context.read<DailyVerseAssignmentProvider>();
        final navigator = Navigator.of(context);
        await assignments.refresh();
        final assignment = assignments.assignment;
        if (!context.mounted) return;
        if (assignment == null) {
          navigator.pop();
          return;
        }
        navigator.pop();
        await openDailyVerseSubmit(navigator.context, assignment, assignments.config);
      },
      child: Text(context.tr('Editar envío')),
    );
  }
}
