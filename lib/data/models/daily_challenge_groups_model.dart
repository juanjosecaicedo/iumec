import '../../domain/entities/daily_challenge_groups.dart';
import 'daily_challenge_competition_model.dart';
import 'daily_challenge_json.dart';
import 'friend_challenge_model.dart';
import 'daily_challenge_league_model.dart';
import 'daily_challenge_progress_model.dart';

class ChallengeGroupsModel {
  static ChallengeGroupStanding _standing(Map<String, dynamic> j) => ChallengeGroupStanding(
        rank: jInt(j['rank']) ?? 0,
        groupId: jInt(j['small_group_id']) ?? 0,
        name: jStr(j['name']) ?? '',
        leaderName: jStr(j['leader_name']),
        membersCount: jInt(j['members_count']) ?? 0,
        score: jDouble(j['score']),
        answeredToday: jInt(j['answered_today']) ?? 0,
        groupStreak: jInt(j['group_streak']) ?? 0,
        isMine: jBool(j['is_mine']),
      );

  static ChallengeGroupCompetition competition(Map<String, dynamic> j) {
    final mine = jMap(j['my_group']);
    return ChallengeGroupCompetition(
      id: jInt(j['id']) ?? 0,
      name: jStr(j['name']) ?? '',
      prize: jStr(j['prize']),
      scoring: jStr(j['scoring']) ?? 'average',
      startsOn: jDate(j['starts_on']),
      endsOn: jDate(j['ends_on']),
      status: jStr(j['status']) ?? 'active',
      daysLeft: jInt(j['days_left']) ?? 0,
      totalGroups: jInt(j['total_groups']) ?? 0,
      myGroup: _standing(mine),
      myPoints: jInt(mine['my_points']) ?? 0,
      behindBy: mine['behind_by'] == null ? null : jDouble(mine['behind_by']),
      aheadName: jStr(mine['ahead_name']),
      standings: jMaps(j['standings']).map(_standing).toList(),
    );
  }

  static ChallengeGroupSummary? summary(dynamic v) {
    final j = jMap(v);
    if (j.isEmpty) return null;
    return ChallengeGroupSummary(
      id: jInt(j['id']) ?? 0,
      name: jStr(j['name']) ?? '',
      groupName: jStr(j['group_name']) ?? '',
      rank: jInt(j['rank']) ?? 0,
      total: jInt(j['total']) ?? 0,
      answeredToday: jInt(j['answered_today']) ?? 0,
      membersCount: jInt(j['members_count']) ?? 0,
    );
  }

  static ChallengeProgress progress(Map<String, dynamic> j) => ChallengeProgress(
        streak: ChallengeStreakModel.fromJson(jMap(j['streak'])),
        missions: ChallengeMissionsModel.fromJson(jMap(j['missions'])),
        league: ChallengeLeagueModel.fromJson(jMap(j['league'])),
        group: summary(j['group']),
        badges: ChallengeBadgeModel.summary(jMap(j['badges'])),
        competition: j['competition'] is Map<String, dynamic>
            ? ChallengeCompetitionModel.summary(j['competition'] as Map<String, dynamic>)
            : null,
        friends: j['friends'] is Map<String, dynamic> ? FriendChallengeModel.progress(j['friends'] as Map<String, dynamic>) : null,
      );
}
