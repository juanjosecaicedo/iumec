import 'daily_challenge.dart';

/// Stages of a competition: applications → voting → scheduled → active → finished.
enum CompetitionStage { applications, voting, scheduled, active, finished }

CompetitionStage competitionStageOf(String? value) => switch (value) {
      'applications' => CompetitionStage.applications,
      'voting' => CompetitionStage.voting,
      'active' => CompetitionStage.active,
      'finished' => CompetitionStage.finished,
      _ => CompetitionStage.scheduled,
    };

/// A competition between cells or churches as the member sees it in a list.
class ChallengeCompetition {
  final int id;
  final String name;

  /// 'cells' or 'churches'.
  final String scope;
  final String? imageUrl;
  final CompetitionStage stage;
  final bool hasRepresentatives;
  final int seats;
  final DateTime startsOn;
  final DateTime endsOn;
  final int daysLeft;
  final int totalUnits;

  /// The member's church or cell in this competition.
  final String unitName;
  final bool isRepresentative;
  final bool hasApplied;

  const ChallengeCompetition({
    required this.id,
    required this.name,
    required this.scope,
    this.imageUrl,
    required this.stage,
    required this.hasRepresentatives,
    required this.seats,
    required this.startsOn,
    required this.endsOn,
    required this.daysLeft,
    required this.totalUnits,
    required this.unitName,
    required this.isRepresentative,
    required this.hasApplied,
  });

  bool get betweenChurches => scope == 'churches';
}

/// The member's church or cell, with its place once the competition started.
class CompetitionMyUnit {
  final int id;
  final String name;
  final int membersCount;
  final int? rank;
  final double? score;
  final double? behindBy;

  const CompetitionMyUnit({required this.id, required this.name, required this.membersCount, this.rank, this.score, this.behindBy});
}

/// The member's own application.
class CompetitionCandidacy {
  final int id;

  /// 'applied', 'elected', 'not_elected' or 'removed'.
  final String status;
  final String? pitch;
  final int? votesCount;
  final int? electedRank;

  const CompetitionCandidacy({required this.id, required this.status, this.pitch, this.votesCount, this.electedRank});

  bool get elected => status == 'elected';
}

/// A member who applied to represent the group. Votes show only after the election.
class CompetitionCandidate {
  final int id;
  final int memberId;
  final String name;
  final String? pitch;
  final bool isMe;
  final String status;
  final int? votesCount;
  final int? electedRank;
  final int streak;
  final int correctCount;

  const CompetitionCandidate({
    required this.id,
    this.memberId = 0,
    required this.name,
    this.pitch,
    required this.isMe,
    required this.status,
    this.votesCount,
    this.electedRank,
    required this.streak,
    required this.correctCount,
  });

  bool get elected => status == 'elected';
}

/// The member's votes in their group.
class CompetitionVoteState {
  final bool isOpen;
  final int votesLeft;
  final List<int> votedCandidateIds;
  final int? votersCount;

  const CompetitionVoteState({required this.isOpen, required this.votesLeft, required this.votedCandidateIds, this.votersCount});
}

/// A row of the standings.
class CompetitionStanding {
  final int rank;
  final int unitId;
  final String name;
  final double score;
  final int membersCount;
  final int answeredToday;
  final int? representativesCount;
  final bool isMine;

  const CompetitionStanding({
    required this.rank,
    required this.unitId,
    required this.name,
    required this.score,
    required this.membersCount,
    required this.answeredToday,
    this.representativesCount,
    required this.isMine,
  });
}

/// A representative of the member's group and their points.
class CompetitionRepresentative {
  final int memberId;
  final String name;
  final int points;
  final bool answeredToday;

  const CompetitionRepresentative({required this.memberId, required this.name, required this.points, required this.answeredToday});
}

/// Today's round for a representative.
class CompetitionRoundSummary {
  final DateTime date;
  final int number;
  final int rounds;
  final int total;
  final int answered;
  final int pointsToday;

  const CompetitionRoundSummary({
    required this.date,
    required this.number,
    required this.rounds,
    required this.total,
    required this.answered,
    required this.pointsToday,
  });

  bool get done => total > 0 && answered >= total;
}

/// Everything the competition screen shows to the member.
class ChallengeCompetitionDetail {
  final ChallengeCompetition competition;
  final String? description;
  final String? prize;
  final int questionsPerDay;
  final DateTime? applicationsStartOn;
  final DateTime? applicationsEndOn;
  final DateTime? votingStartOn;
  final DateTime? votingEndOn;
  final CompetitionMyUnit myUnit;
  final CompetitionCandidacy? myCandidacy;
  final CompetitionVoteState? vote;
  final List<CompetitionCandidate> candidates;
  final CompetitionRoundSummary? round;
  final List<CompetitionStanding> standings;
  final List<CompetitionRepresentative> representatives;

  const ChallengeCompetitionDetail({
    required this.competition,
    this.description,
    this.prize,
    required this.questionsPerDay,
    this.applicationsStartOn,
    this.applicationsEndOn,
    this.votingStartOn,
    this.votingEndOn,
    required this.myUnit,
    this.myCandidacy,
    this.vote,
    this.candidates = const [],
    this.round,
    this.standings = const [],
    this.representatives = const [],
  });

  CompetitionStage get stage => competition.stage;

  /// An application that still counts (not withdrawn by an admin).
  bool get hasApplied => myCandidacy != null && myCandidacy!.status != 'removed';

  List<CompetitionCandidate> get elected => candidates.where((c) => c.elected).toList();
}

/// Today's questions of a competition round, with the representative's answers.
class CompetitionRound {
  final CompetitionRoundSummary summary;
  final List<DailyChallengeQuestion> questions;

  /// Bible reference of each question, by question id.
  final Map<int, String> references;

  const CompetitionRound({required this.summary, required this.questions, this.references = const {}});

  DailyChallengeQuestion? get next {
    for (final q in questions) {
      if (q.answer == null) return q;
    }
    return null;
  }
}
