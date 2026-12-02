import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/worship_assignment.dart';
import 'decline_form.dart';

/// Asks why the member declines. Returns the reason text ('' if none) or null
/// when cancelled.
Future<String?> showDeclineSheet(
  BuildContext context,
  WorshipAssignment a, {
  List<DateTime> serviceDates = const [],
}) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => DeclineForm(assignment: a, serviceDates: serviceDates),
);
