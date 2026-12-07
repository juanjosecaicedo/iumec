import 'daily_challenge.dart';
import 'daily_challenge_progress.dart';

class DailyChallengeStats {
  final int totalPoints;
  final int answeredCount;
  final int correctCount;
  final int currentStreak;
  final int bestStreak;
  final int? monthRank;
  final int? monthRankedMembers;
  final int streakFreezes;

  const DailyChallengeStats({
    this.totalPoints = 0,
    this.answeredCount = 0,
    this.correctCount = 0,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.monthRank,
    this.monthRankedMembers,
    this.streakFreezes = 0,
  });
}

/// System settings the app needs to know to show or hide parts of the module.
class DailyChallengeSettings {
  final int maxPerDay;
  final bool rankingVisible;

  /// 'practice' or 'hidden'.
  final String pastMode;

  const DailyChallengeSettings({
    this.maxPerDay = 1,
    this.rankingVisible = true,
    this.pastMode = 'practice',
  });

  bool get practiceEnabled => pastMode == 'practice';
}

class DailyChallengeToday {
  final DateTime date;
  final bool enabled;
  final List<DailyChallengeQuestion> questions;
  final DailyChallengeStats stats;
  final DailyChallengeSettings settings;

  const DailyChallengeToday({
    required this.date,
    required this.enabled,
    required this.questions,
    required this.stats,
    required this.settings,
  });

  int get answeredCount => questions.where((q) => q.isAnswered).length;
  bool get completed => questions.isNotEmpty && answeredCount == questions.length;

  DailyChallengeQuestion? get current {
    for (final q in questions) {
      if (q.isCurrent) return q;
    }
    return null;
  }
}

/// What the server returns after answering.
class DailyChallengeAnswerResult {
  final DailyChallengeAnswer answer;
  final DailyChallengeStats stats;
  final int? nextQuestionId;
  final int remainingToday;

  /// What the answer set off, for the celebrations.
  final List<ChallengeEvent> events;

  const DailyChallengeAnswerResult({
    required this.answer,
    required this.stats,
    this.nextQuestionId,
    this.remainingToday = 0,
    this.events = const [],
  });
}
