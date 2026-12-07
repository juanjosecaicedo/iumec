import '../../domain/entities/daily_challenge_progress.dart';
import 'daily_challenge_json.dart';

class ChallengeEventModel {
  static ChallengeEvent fromJson(Map<String, dynamic> j) => ChallengeEvent(
        type: jStr(j['type']) ?? '',
        days: jInt(j['days']),
        points: jInt(j['points']),
        freezes: jInt(j['freezes']),
        mission: jStr(j['mission']),
        title: jStr(j['title']),
        badge: jStr(j['badge']),
        level: jInt(j['level']),
        name: jStr(j['name']),
      );

  static List<ChallengeEvent> list(dynamic v) => jMaps(v).map(fromJson).toList();
}

class ChallengeStreakModel {
  static List<ChallengeStreakDay> _days(dynamic v) => jMaps(v)
      .map((d) => ChallengeStreakDay(date: jDate(d['date']), state: jStr(d['state']) ?? 'missed'))
      .toList();

  static ChallengeStreakInfo fromJson(Map<String, dynamic> j) {
    final next = jMap(j['next_milestone']);
    return ChallengeStreakInfo(
      current: jInt(j['current']) ?? 0,
      best: jInt(j['best']) ?? 0,
      answeredToday: jBool(j['answered_today']),
      freezes: jInt(j['freezes']) ?? 0,
      freezesMax: jInt(j['freezes_max']) ?? 0,
      freezesEnabled: jBool(j['freezes_enabled'], true),
      freezeEvery: jInt(j['freeze_every']) ?? 0,
      lastFreezeUsedOn: jDateOrNull(j['last_freeze_used_on']),
      nextMilestoneDays: jInt(next['days']),
      nextMilestoneRemaining: jInt(next['remaining']),
      week: _days(j['week']),
      days: _days(j['days']),
      milestones: jMaps(j['milestones'])
          .map((m) => ChallengeMilestone(days: jInt(m['days']) ?? 0, reached: jBool(m['reached'])))
          .toList(),
    );
  }
}

class ChallengeMissionsModel {
  static ChallengeMission _mission(Map<String, dynamic> j) => ChallengeMission(
        id: jInt(j['id']) ?? 0,
        metric: jStr(j['metric']) ?? '',
        title: jStr(j['title']) ?? '',
        frequency: jStr(j['frequency']) ?? 'daily',
        progress: jInt(j['progress']) ?? 0,
        goal: jInt(j['goal']) ?? 1,
        rewardPoints: jInt(j['reward_points']) ?? 0,
        rewardFreeze: jBool(j['reward_freeze']),
        completed: jBool(j['completed']),
      );

  static ChallengeMissions fromJson(Map<String, dynamic> j) {
    final chest = jMap(j['chest']);
    return ChallengeMissions(
      enabled: jBool(j['enabled']),
      daily: jMaps(j['daily']).map(_mission).toList(),
      weekly: jMaps(j['weekly']).map(_mission).toList(),
      chestPoints: jInt(chest['points']) ?? 0,
      chestCompleted: jInt(chest['completed']) ?? 0,
      chestTotal: jInt(chest['total']) ?? 0,
      chestOpened: jBool(chest['opened']),
    );
  }
}
