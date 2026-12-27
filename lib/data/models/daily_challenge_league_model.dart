import '../../domain/entities/daily_challenge_league.dart';
import 'daily_challenge_json.dart';

class ChallengeLeagueModel {
  static ChallengeLeagueOutcome? _previous(dynamic v) {
    final j = jMap(v);
    if (j.isEmpty) return null;
    return ChallengeLeagueOutcome(
      weekStart: jDate(j['week_start']),
      weekEnd: jDate(j['week_end']),
      result: jStr(j['result']) ?? 'stayed',
      fromDivision: jStr(j['from_division']) ?? '',
      toDivision: jStr(j['to_division']) ?? '',
      fromLevel: jInt(j['from_level']),
      toLevel: jInt(j['to_level']),
      position: jInt(j['position']),
      membersCount: jInt(j['members_count']) ?? 0,
      points: jInt(j['points']) ?? 0,
      daysAnswered: jInt(j['days_answered']) ?? 0,
    );
  }

  /// Reads both the full league and the hub's summary of it.
  static ChallengeLeague fromJson(Map<String, dynamic> j) {
    final rows = jMaps(j['rows'])
        .map((r) => ChallengeLeagueRow(
              rank: jInt(r['rank']) ?? 0,
              displayName: jStr(r['display_name']) ?? '',
              churchName: jStr(r['church_name']),
              points: jInt(r['points']) ?? 0,
              zone: jStr(r['zone']),
              isMe: jBool(r['is_me']),
              avatarUrl: jStr(r['avatar_url']),
            ))
        .toList();
    final me = rows.where((r) => r.isMe).firstOrNull;

    return ChallengeLeague(
      enabled: jBool(j['enabled']),
      joined: jBool(j['joined']),
      division: jInt(j['division']) ?? 1,
      divisionName: jStr(j['division_name']) ?? '',
      divisions: (j['divisions'] is List) ? (j['divisions'] as List).map((e) => e.toString()).toList() : const [],
      promote: jInt(j['promote']) ?? 0,
      demote: jInt(j['demote']) ?? 0,
      endsAt: jDateOrNull(j['ends_at']),
      rank: jInt(j['rank']) ?? me?.rank,
      total: jInt(j['total']) ?? rows.length,
      zone: j.containsKey('zone') ? jStr(j['zone']) : me?.zone,
      rows: rows,
      previous: _previous(j['previous']),
    );
  }
}

class ChallengeBadgeModel {
  static ChallengeBadge fromJson(Map<String, dynamic> j) => ChallengeBadge(
        badge: jStr(j['badge']) ?? '',
        name: jStr(j['name']) ?? '',
        description: jStr(j['description']) ?? '',
        level: jInt(j['level']) ?? 0,
        maxLevel: jInt(j['max_level']) ?? 1,
        value: jInt(j['value']) ?? 0,
        nextThreshold: jInt(j['next_threshold']),
        earnedAt: jDateOrNull(j['earned_at']),
      );

  static ChallengeBadgesSummary summary(Map<String, dynamic> j) {
    final next = jMap(j['next']);
    return ChallengeBadgesSummary(
      enabled: jBool(j['enabled']),
      earned: jInt(j['earned']) ?? 0,
      total: jInt(j['total_levels']) ?? 0,
      nextBadge: jStr(next['badge']),
      nextName: jStr(next['name']),
      nextLevel: jInt(next['level']),
      nextRemaining: jInt(next['remaining']),
    );
  }
}
