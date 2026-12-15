import '../../domain/entities/spiritual_profile.dart';

class SpiritualProfileModel extends SpiritualProfile {
  const SpiritualProfileModel({
    required super.memberId,
    required super.score,
    super.breakdown,
    required super.milestones,
    super.challengeAccuracy,
  });

  factory SpiritualProfileModel.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? json;
    final rawBreakdown = data['breakdown'] as Map<String, dynamic>? ?? {};
    final breakdown = rawBreakdown.map(
      (k, v) => MapEntry(k, (v as num?)?.toInt() ?? 0),
    );
    final rawMilestones = data['milestones'] as Map<String, dynamic>? ?? {};
    final rawTeams = rawMilestones['teams'] as List<dynamic>? ?? const [];
    final challenge = data['daily_challenge'] as Map<String, dynamic>? ?? const {};

    return SpiritualProfileModel(
      memberId: (data['member_id'] as num?)?.toInt() ?? 0,
      score: (data['score'] as num?)?.toInt() ?? 0,
      breakdown: breakdown,
      challengeAccuracy: (challenge['accuracy'] as num?)?.toInt(),
      milestones: SpiritualMilestones(
        madeDecision: rawMilestones['made_decision'] as bool? ?? false,
        decisionDate: rawMilestones['decision_date'] as String?,
        baptized: rawMilestones['baptized'] as bool? ?? false,
        baptismDate: rawMilestones['baptism_date'] as String?,
        isPastor: rawMilestones['is_pastor'] as bool? ?? false,
        teamsCount: (rawMilestones['teams_count'] as num?)?.toInt() ?? 0,
        teams: rawTeams.map((e) => e.toString()).toList(),
      ),
    );
  }
}
