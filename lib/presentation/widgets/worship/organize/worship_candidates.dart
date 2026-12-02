import '../../../providers/worship_schedule_editor_provider.dart';
import 'worship_candidate.dart';

/// Members of the worship groups who are not yet on [positionId], with whether
/// they can serve in the plan. Available people come first.
List<WorshipCandidate> worshipCandidatesFor(
  WorshipScheduleEditorProvider editor,
  int positionId,
) {
  final taken = editor.plan!
      .peopleIn(positionId)
      .map((p) => p.memberId)
      .toSet();
  final seen = <int>{};
  final list = [
    for (final g in editor.groups)
      for (final m in g.members)
        if (!taken.contains(m.memberId) && seen.add(m.memberId))
          WorshipCandidate(
            memberId: m.memberId,
            name: m.fullName,
            teamId: g.id,
            groupName: g.name,
            availability: editor.availabilityFor(m.memberId),
          ),
  ];
  // Dart's sort is not stable: rank by position in the list as a tie-break.
  final order = {for (var i = 0; i < list.length; i++) list[i]: i};
  list.sort((a, b) {
    final r = a.rank.compareTo(b.rank);
    return r != 0 ? r : order[a]!.compareTo(order[b]!);
  });
  return list;
}
