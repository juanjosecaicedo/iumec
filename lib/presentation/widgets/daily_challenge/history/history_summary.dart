import '../../../../domain/entities/daily_challenge.dart';
import '../../../../domain/entities/daily_challenge_ranking.dart';

/// An earlier day in figures. Practice does not count: neither its right
/// answers nor its points were part of that day.
class HistorySummary {
  final int total;
  final int right;
  final int points;
  final int pending;

  const HistorySummary({required this.total, required this.right, required this.points, required this.pending});

  factory HistorySummary.of(DailyChallengeHistoryDay day) {
    final counted = day.questions.map((q) => q.answer).nonNulls.where((a) => !a.isPractice);
    return HistorySummary(
      total: day.questions.length,
      right: counted.where((a) => a.isCorrect).length,
      points: counted.fold(0, (sum, a) => sum + a.pointsAwarded),
      pending: day.questions.where((q) => q.answer == null).length,
    );
  }

  double get share => total == 0 ? 0 : right / total;

  /// The questions still to practice in [days], the latest day first.
  static List<DailyChallengeQuestion> pendingIn(List<DailyChallengeHistoryDay> days) =>
      [for (final day in days) ...day.questions.where((q) => q.answer == null)];
}
