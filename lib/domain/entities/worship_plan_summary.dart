enum WorshipPlanState { draft, published }

/// One person scheduled on a plan, as the scheduler sees it.
class WorshipScheduledPerson {
  final int id;
  final int memberId;
  final String fullName;
  final int positionId;
  final String positionName;
  final bool leadsWorship;
  final int? teamId;
  final String status;

  const WorshipScheduledPerson({
    required this.id,
    required this.memberId,
    required this.fullName,
    required this.positionId,
    required this.positionName,
    this.leadsWorship = false,
    this.teamId,
    this.status = 'pending',
  });
}

/// A service or event plan with the people on it (the list or the editor).
class WorshipPlanSummary {
  final int id;
  final String title;
  final DateTime startsAt;
  final DateTime? endsAt;
  final WorshipPlanState state;
  final int assignmentsCount;
  final List<WorshipScheduledPerson> people;

  const WorshipPlanSummary({
    required this.id,
    required this.title,
    required this.startsAt,
    this.endsAt,
    this.state = WorshipPlanState.draft,
    this.assignmentsCount = 0,
    this.people = const [],
  });

  bool get isDraft => state == WorshipPlanState.draft;

  /// The end the server assumes when the plan has none.
  DateTime get effectiveEnd => endsAt ?? startsAt.add(const Duration(hours: 2));

  List<WorshipScheduledPerson> peopleIn(int positionId) =>
      people.where((p) => p.positionId == positionId).toList();
}
