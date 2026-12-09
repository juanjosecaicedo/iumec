import 'daily_challenge_league.dart';
import 'daily_challenge_progress.dart';
import 'daily_challenge_competition.dart';
import 'friend_challenge.dart';

class ChallengeGroupStanding {
  final int rank;
  final int groupId;
  final String name;
  final String? leaderName;
  final int membersCount;
  final double score;
  final int answeredToday;
  final int groupStreak;
  final bool isMine;

  const ChallengeGroupStanding({
    required this.rank,
    required this.groupId,
    required this.name,
    this.leaderName,
    required this.membersCount,
    required this.score,
    required this.answeredToday,
    required this.groupStreak,
    required this.isMine,
  });
}

class ChallengeGroupCompetition {
  final int id;
  final String name;
  final String? prize;

  /// 'average' or 'total'.
  final String scoring;
  final DateTime startsOn;
  final DateTime endsOn;

  /// 'active' or 'finished'.
  final String status;
  final int daysLeft;
  final int totalGroups;
  final ChallengeGroupStanding myGroup;
  final int myPoints;
  final double? behindBy;
  final String? aheadName;
  final List<ChallengeGroupStanding> standings;

  const ChallengeGroupCompetition({
    required this.id,
    required this.name,
    this.prize,
    required this.scoring,
    required this.startsOn,
    required this.endsOn,
    required this.status,
    required this.daysLeft,
    required this.totalGroups,
    required this.myGroup,
    required this.myPoints,
    this.behindBy,
    this.aheadName,
    required this.standings,
  });
}

/// The hub's short version of the member's cell competition.
class ChallengeGroupSummary {
  final int id;
  final String name;
  final String groupName;
  final int rank;
  final int total;
  final int answeredToday;
  final int membersCount;

  const ChallengeGroupSummary({
    required this.id,
    required this.name,
    required this.groupName,
    required this.rank,
    required this.total,
    required this.answeredToday,
    required this.membersCount,
  });
}

/// Everything the hub shows around today's questions.
class ChallengeProgress {
  final ChallengeStreakInfo streak;
  final ChallengeMissions missions;
  final ChallengeLeague league;
  final ChallengeGroupSummary? group;
  final ChallengeBadgesSummary badges;

  /// The competition that needs the member most (running, voting, applications…).
  final ChallengeCompetition? competition;

  /// Friend challenges: invitations and ongoing ones; null when turned off.
  final FriendsProgress? friends;

  const ChallengeProgress({
    this.streak = const ChallengeStreakInfo(),
    this.missions = const ChallengeMissions(),
    this.league = const ChallengeLeague(),
    this.group,
    this.badges = const ChallengeBadgesSummary(),
    this.competition,
    this.friends,
  });
}
