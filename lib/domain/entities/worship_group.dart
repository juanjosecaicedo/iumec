class WorshipGroupMember {
  final int memberId;
  final String fullName;
  final bool isLeader;

  const WorshipGroupMember({
    required this.memberId,
    required this.fullName,
    this.isLeader = false,
  });
}

/// A team of the church that serves in worship. [id] is the worship team id,
/// [teamId] is the church team behind it.
class WorshipGroup {
  final int id;
  final int teamId;
  final String name;
  final List<WorshipGroupMember> members;

  const WorshipGroup({
    required this.id,
    required this.teamId,
    required this.name,
    this.members = const [],
  });
}

/// A church team that is not a worship group yet.
class WorshipAvailableTeam {
  final int id;
  final String name;

  const WorshipAvailableTeam({required this.id, required this.name});
}
