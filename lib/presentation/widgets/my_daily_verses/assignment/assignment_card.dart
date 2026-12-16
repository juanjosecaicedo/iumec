import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../domain/entities/daily_verse_my_assignment.dart';
import '../../../providers/daily_verse_assignment_provider.dart';
import '../../../screens/daily_verse_submit/open_daily_verse_submit.dart';
import 'assignment_changed_notice.dart';
import 'assignment_changes.dart';
import 'assignment_invitation.dart';
import 'assignment_submitted.dart';
import 'assignment_upload.dart';

/// The member's daily verse assignment in its current state, or the notice
/// that it changed. Nothing when there is neither.
class AssignmentCard extends StatelessWidget {
  final VoidCallback? onFormClosed;

  const AssignmentCard({super.key, this.onFormClosed});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DailyVerseAssignmentProvider>();
    final assignment = provider.assignment;
    final config = provider.config;
    void open() => openDailyVerseSubmit(context, assignment!, config, onClosed: onFormClosed);

    final Widget? card = switch (assignment) {
      null => provider.assignmentChanged ? AssignmentChangedNotice(onDismiss: provider.dismissChange) : null,
      DailyVerseMyAssignment a when a.isNotified => AssignmentInvitation(assignment: a),
      DailyVerseMyAssignment a when a.isChangesRequested => AssignmentChanges(assignment: a, onFix: open),
      DailyVerseMyAssignment a when a.isSubmitted => AssignmentSubmitted(assignment: a, config: config, onEdit: open),
      DailyVerseMyAssignment a when a.isAccepted => AssignmentUpload(assignment: a, onUpload: open),
      _ => null,
    };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: card == null
          ? const SizedBox.shrink()
          : KeyedSubtree(key: ValueKey('${assignment?.id}-${assignment?.status}'), child: card),
    );
  }
}
