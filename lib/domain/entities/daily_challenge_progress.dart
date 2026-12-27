/// Something an answer set off that the app celebrates (milestone, freeze,
/// mission, chest, badge). Only the fields of its [type] are filled.
class ChallengeEvent {
  final String type;
  final int? days;
  final int? points;
  final int? freezes;
  final String? mission;
  final String? title;
  final String? badge;
  final int? level;
  final String? name;

  const ChallengeEvent({
    required this.type,
    this.days,
    this.points,
    this.freezes,
    this.mission,
    this.title,
    this.badge,
    this.level,
    this.name,
  });

  static const milestone = 'streak_milestone';
  static const streakBonus = 'streak_bonus';
  static const freezeEarned = 'freeze_earned';
  static const freezeConverted = 'freeze_converted';
  static const freezeUsed = 'freeze_used';
  static const missionCompleted = 'mission_completed';
  static const chestOpened = 'chest_opened';
  static const badgeEarned = 'badge';

  /// Worth a full-screen celebration; the rest show as reward lines. The
  /// chest is opened by the member, in the missions.
  bool get isBig => type == milestone || type == badgeEarned || type == freezeUsed;
}

/// 'answered', 'frozen', 'rest', 'missed', 'today' or 'upcoming'.
class ChallengeStreakDay {
  final DateTime date;
  final String state;
  const ChallengeStreakDay({required this.date, required this.state});
}

class ChallengeMilestone {
  final int days;
  final bool reached;
  const ChallengeMilestone({required this.days, required this.reached});
}

class ChallengeStreakInfo {
  final int current;
  final int best;
  final bool answeredToday;
  final int freezes;
  final int freezesMax;
  final bool freezesEnabled;
  final int freezeEvery;
  final DateTime? lastFreezeUsedOn;
  final int? nextMilestoneDays;
  final int? nextMilestoneRemaining;
  final List<ChallengeStreakDay> week;
  final List<ChallengeStreakDay> days;
  final List<ChallengeMilestone> milestones;

  const ChallengeStreakInfo({
    this.current = 0,
    this.best = 0,
    this.answeredToday = false,
    this.freezes = 0,
    this.freezesMax = 2,
    this.freezesEnabled = true,
    this.freezeEvery = 7,
    this.lastFreezeUsedOn,
    this.nextMilestoneDays,
    this.nextMilestoneRemaining,
    this.week = const [],
    this.days = const [],
    this.milestones = const [],
  });
}

class ChallengeMission {
  final int id;
  final String metric;
  final String title;
  final String frequency;
  final int progress;
  final int goal;
  final int rewardPoints;
  final bool rewardFreeze;
  final bool completed;

  const ChallengeMission({
    required this.id,
    required this.metric,
    required this.title,
    required this.frequency,
    required this.progress,
    required this.goal,
    required this.rewardPoints,
    required this.rewardFreeze,
    required this.completed,
  });

  double get ratio => goal <= 0 ? 0 : (progress / goal).clamp(0, 1).toDouble();
}

class ChallengeMissions {
  final bool enabled;
  final List<ChallengeMission> daily;
  final List<ChallengeMission> weekly;
  final int chestPoints;
  final int chestCompleted;
  final int chestTotal;
  final bool chestOpened;

  const ChallengeMissions({
    this.enabled = false,
    this.daily = const [],
    this.weekly = const [],
    this.chestPoints = 0,
    this.chestCompleted = 0,
    this.chestTotal = 0,
    this.chestOpened = false,
  });
}
