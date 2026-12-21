/// Someone in a team's channel. Only what any participant may see.
class ChannelPerson {
  final String type;
  final int id;
  final String name;

  /// Only for candidates: they already belong to the team or the channel.
  final bool inTeam;

  /// Their congregation, when the chat may reach other ones.
  final String? churchName;

  /// Their photo or pack avatar, or null to show initials.
  final String? avatarUrl;

  const ChannelPerson({
    required this.type,
    required this.id,
    required this.name,
    this.inTeam = false,
    this.churchName,
    this.avatarUrl,
  });

  bool isMember(int memberId) => type == 'member' && id == memberId;
}

class ChannelPeople {
  final List<ChannelPerson> leaders;
  final List<ChannelPerson> members;

  /// Staff who can read the channel without belonging to the team.
  final List<ChannelPerson> readers;

  /// The signed-in member leads this team.
  final bool canManage;

  const ChannelPeople({
    required this.leaders,
    required this.members,
    required this.readers,
    required this.canManage,
  });

  int get count => leaders.length + members.length;
}

class TeamCandidatesPage {
  final List<ChannelPerson> items;
  final bool hasMore;

  const TeamCandidatesPage(this.items, {required this.hasMore});
}
