enum WorshipAssignmentStatus { pending, accepted, declined }

/// A member's invitation to serve in one worship service.
class WorshipAssignment {
  final int id;
  final int planId;
  final String planTitle;
  final DateTime planStartsAt;
  final String positionName;
  final bool leadsWorship;
  final WorshipAssignmentStatus status;
  final String? declineReason;
  final String? publishedBy;
  final int songsCount;

  const WorshipAssignment({
    required this.id,
    required this.planId,
    required this.planTitle,
    required this.planStartsAt,
    required this.positionName,
    required this.leadsWorship,
    required this.status,
    this.declineReason,
    this.publishedBy,
    this.songsCount = 0,
  });

  bool get isPending => status == WorshipAssignmentStatus.pending;
}
