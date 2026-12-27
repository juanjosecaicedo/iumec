import '../../../../domain/entities/daily_challenge_progress.dart';

/// Where the streak of today began, looking back through the [days] of the
/// month on screen: covered days and days without a question keep it alive.
/// Null when it is not running in them, or when it began before them.
DateTime? streakStart(ChallengeStreakInfo streak, List<ChallengeStreakDay> days) {
  if (streak.current == 0) return null;
  final last = days.lastIndexWhere((d) => d.state == 'answered');
  final waiting = days.lastIndexWhere((d) => d.state == 'today');
  if (last < 0 || (waiting < 0 && !streak.answeredToday)) return null;
  var left = streak.current;
  for (var i = last; i >= 0; i--) {
    if (days[i].state != 'answered') continue;
    left--;
    if (left == 0) return days[i].date;
  }
  return null;
}
