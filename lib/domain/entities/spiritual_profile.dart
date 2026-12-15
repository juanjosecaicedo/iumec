class SpiritualMilestones {
  final bool madeDecision;
  final String? decisionDate;
  final bool baptized;
  final String? baptismDate;
  final bool isPastor;
  final int teamsCount;
  final List<String> teams;

  const SpiritualMilestones({
    this.madeDecision = false,
    this.decisionDate,
    this.baptized = false,
    this.baptismDate,
    this.isPastor = false,
    this.teamsCount = 0,
    this.teams = const [],
  });
}

class SpiritualProfile {
  final int memberId;
  final int score;
  final Map<String, int> breakdown;
  final SpiritualMilestones milestones;

  /// Share of correct answers in the daily challenge (0–100), or null until
  /// the member answers enough questions for it to count.
  final int? challengeAccuracy;

  const SpiritualProfile({
    required this.memberId,
    required this.score,
    this.breakdown = const {},
    required this.milestones,
    this.challengeAccuracy,
  });
}
