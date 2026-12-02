/// One person scheduled in a plan, with the position they play.
class WorshipPlanAssignment {
  final int id;
  final int memberId;
  final String fullName;
  final String positionName;
  final bool leadsWorship;
  final String status;

  /// Section of the team it belongs to ("Voz", "Banda"); null if none.
  final String? groupName;

  /// Only sent to the person themselves and to those who schedule.
  final String? declineReason;

  const WorshipPlanAssignment({
    required this.id,
    required this.memberId,
    required this.fullName,
    required this.positionName,
    required this.leadsWorship,
    required this.status,
    this.declineReason,
    this.groupName,
  });

  bool get isAccepted => status == 'accepted';
  bool get isDeclined => status == 'declined';
  bool get isPending => !isAccepted && !isDeclined;
}
