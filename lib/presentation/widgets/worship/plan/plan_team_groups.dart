import '../../../../domain/entities/worship_plan_assignment.dart';

/// Splits the team by `group_name`, in the order the API sent them. Whoever
/// leads goes first inside each group; people without a group come last under
/// a `null` key.
List<MapEntry<String?, List<WorshipPlanAssignment>>> groupPlanTeam(
  List<WorshipPlanAssignment> assignments,
) {
  final groups = <String?, List<WorshipPlanAssignment>>{};
  for (final a in assignments) {
    (groups[a.groupName] ??= []).add(a);
  }
  final named = groups.entries.where((e) => e.key != null);
  final others = groups.entries.where((e) => e.key == null);
  return [
    for (final e in [...named, ...others])
      MapEntry(e.key, [
        ...e.value.where((a) => a.leadsWorship),
        ...e.value.where((a) => !a.leadsWorship),
      ]),
  ];
}
