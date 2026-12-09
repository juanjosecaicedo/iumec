/// Friend challenges: competitions members create for friends, teams against
/// teams or everyone on their own, scored with the daily challenge points.
enum FriendStage { pending, lobby, active, finished, cancelled }

FriendStage friendStageOf(String? value) => FriendStage.values.firstWhere(
      (s) => s.name == value,
      orElse: () => FriendStage.lobby,
    );

/// What lists and cards show of a challenge.
class FriendChallengeSummary {
  final int id;
  final String name;

  /// flame, star, bible, crown, mountain or leaf.
  final String cover;
  final bool isTeams;
  final bool network;
  final FriendStage stage;
  final DateTime startsOn;
  final DateTime endsOn;
  final int days;
  final int? dayNumber;
  final int? daysToStart;
  final int? teamsCount;
  final int playersCount;
  final String? cancelReason;

  // In lists: the member's place in it, or who invited them.
  final bool isCreator;
  final String? teamName;
  final int? myRank;
  final bool iWon;
  final String? invitedBy;
  final bool asCaptain;

  const FriendChallengeSummary({
    required this.id,
    required this.name,
    required this.cover,
    required this.isTeams,
    required this.network,
    required this.stage,
    required this.startsOn,
    required this.endsOn,
    required this.days,
    this.dayNumber,
    this.daysToStart,
    this.teamsCount,
    required this.playersCount,
    this.cancelReason,
    this.isCreator = false,
    this.teamName,
    this.myRank,
    this.iWon = false,
    this.invitedBy,
    this.asCaptain = false,
  });
}

/// Limits set in the panel.
class FriendRules {
  final bool network;
  final int minDays;
  final int maxDays;
  final int teamMax;
  final int soloMax;
  final int bonus;
  final int maxCreated;
  final int maxJoined;

  const FriendRules({
    this.network = true,
    this.minDays = 3,
    this.maxDays = 30,
    this.teamMax = 8,
    this.soloMax = 20,
    this.bonus = 3,
    this.maxCreated = 2,
    this.maxJoined = 5,
  });
}

class FriendChallengeList {
  final List<FriendChallengeSummary> invitations;
  final List<FriendChallengeSummary> challenges;
  final FriendRules rules;
  final int created;
  final int joined;

  const FriendChallengeList({
    required this.invitations,
    required this.challenges,
    required this.rules,
    required this.created,
    required this.joined,
  });

  bool get canCreate => created < rules.maxCreated && joined < rules.maxJoined;
}

/// A player: in a team, or on their own.
class FriendPlayer {
  final int memberId;
  final String name;
  final String? church;
  final int points;
  final bool answeredToday;
  final bool isCaptain;
  final bool isMe;
  final bool nudged;
  final int? rank;

  const FriendPlayer({
    required this.memberId,
    required this.name,
    this.church,
    required this.points,
    required this.answeredToday,
    this.isCaptain = false,
    this.isMe = false,
    this.nudged = false,
    this.rank,
  });
}

/// Someone invited who has not answered yet.
class FriendPending {
  final int memberId;
  final String name;
  final String? church;
  final bool isCaptain;

  const FriendPending({required this.memberId, required this.name, this.church, this.isCaptain = false});
}

class FriendTeam {
  final int id;
  final int rank;
  final String name;
  final int? captainMemberId;
  final bool disqualified;
  final List<FriendPlayer> members;
  final List<FriendPending> invited;
  final double average;
  final int bonus;
  final int fullDays;
  final double score;
  final int answeredToday;
  final bool isMine;
  final bool short;

  const FriendTeam({
    required this.id,
    required this.rank,
    required this.name,
    this.captainMemberId,
    required this.disqualified,
    required this.members,
    required this.invited,
    required this.average,
    required this.bonus,
    required this.fullDays,
    required this.score,
    required this.answeredToday,
    required this.isMine,
    required this.short,
  });

  String get captainName => members.where((m) => m.memberId == captainMemberId).firstOrNull?.name ?? '';
}

/// The member's own place in a challenge.
class FriendMe {
  /// invited or accepted.
  final String status;
  final int? teamId;
  final String? teamName;
  final bool isCaptain;
  final String invitedBy;
  final bool asCaptain;
  final int? rank;
  final double? score;
  final double? gap;
  final String? aheadName;

  const FriendMe({
    required this.status,
    this.teamId,
    this.teamName,
    required this.isCaptain,
    required this.invitedBy,
    required this.asCaptain,
    this.rank,
    this.score,
    this.gap,
    this.aheadName,
  });

  bool get accepted => status == 'accepted';
}

/// What the member may do now.
class FriendCan {
  final bool inviteTeam;
  final bool inviteCaptains;
  final bool invitePlayers;
  final bool leave;
  final bool cancel;
  final bool nudge;
  final bool rematch;
  final bool respond;

  const FriendCan({
    this.inviteTeam = false,
    this.inviteCaptains = false,
    this.invitePlayers = false,
    this.leave = false,
    this.cancel = false,
    this.nudge = false,
    this.rematch = false,
    this.respond = false,
  });

  bool get invite => inviteTeam || inviteCaptains || invitePlayers;
}

class FriendChallengeDetail {
  final FriendChallengeSummary summary;
  final String creatorName;
  final String? creatorChurch;
  final bool isCreator;
  final FriendMe me;
  final FriendRules rules;
  final int teamSize;
  final int maxParticipants;
  final int bonus;
  final FriendCan can;
  final List<FriendTeam> teams;
  final List<FriendPlayer> players;
  final List<FriendPending> pendingPlayers;
  final List<FriendPending> pendingCaptains;
  final String? winnerName;
  final bool iWon;

  const FriendChallengeDetail({
    required this.summary,
    required this.creatorName,
    this.creatorChurch,
    required this.isCreator,
    required this.me,
    required this.rules,
    required this.teamSize,
    required this.maxParticipants,
    required this.bonus,
    required this.can,
    this.teams = const [],
    this.players = const [],
    this.pendingPlayers = const [],
    this.pendingCaptains = const [],
    this.winnerName,
    this.iWon = false,
  });

  FriendStage get stage => summary.stage;

  FriendTeam? get myTeam => teams.where((t) => t.isMine).firstOrNull;
}

/// A member found to invite.
class FriendCandidate {
  final int memberId;
  final String name;
  final String? church;
  final int streak;
  final bool available;

  const FriendCandidate({required this.memberId, required this.name, this.church, required this.streak, required this.available});
}

/// What a new challenge is made of before it is sent.
class FriendChallengeDraft {
  final String name;
  final String cover;
  final bool isTeams;
  final bool network;
  final DateTime startsOn;
  final DateTime endsOn;
  final int teamSize;
  final String teamName;
  final int maxParticipants;

  const FriendChallengeDraft({
    required this.name,
    required this.cover,
    required this.isTeams,
    required this.network,
    required this.startsOn,
    required this.endsOn,
    required this.teamSize,
    required this.teamName,
    required this.maxParticipants,
  });
}

/// The hub's short version: invitations, ongoing challenges and the one to show.
class FriendsProgress {
  final int invitations;
  final int ongoing;
  final FriendChallengeSummary? featured;
  final bool featuredIsInvitation;

  const FriendsProgress({required this.invitations, required this.ongoing, this.featured, required this.featuredIsInvitation});
}
