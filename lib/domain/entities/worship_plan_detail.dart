import 'worship_plan_assignment.dart';
import 'worship_setlist_item.dart';

/// A plan with its people and setlist, as `GET worship/plans/{id}` returns it.
class WorshipPlanDetail {
  final int id;
  final String title;
  final DateTime startsAt;
  final DateTime? endsAt;
  final bool isPublished;
  final String? notes;
  final List<WorshipPlanAssignment> assignments;
  final List<WorshipSetlistItem> setlist;
  final bool canEditSetlist;

  const WorshipPlanDetail({
    required this.id,
    required this.title,
    required this.startsAt,
    this.endsAt,
    required this.isPublished,
    this.notes,
    this.assignments = const [],
    this.setlist = const [],
    this.canEditSetlist = false,
  });

  int get confirmedCount => assignments.where((a) => a.isAccepted).length;
  int get pendingCount => assignments.where((a) => a.isPending).length;
  int get declinedCount => assignments.where((a) => a.isDeclined).length;

  /// Whether this member is scheduled to lead worship and has not declined.
  bool isLedBy(int memberId) => assignments.any(
    (a) => a.memberId == memberId && a.leadsWorship && !a.isDeclined,
  );

  bool get hasOverriddenKey => setlist.any((i) => i.keyOverridden);

  int get totalMinutes =>
      setlist.fold(0, (sum, item) => sum + (item.durationMinutes ?? 0));
}
