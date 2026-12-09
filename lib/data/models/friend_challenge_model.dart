import '../../domain/entities/friend_challenge.dart';
import 'daily_challenge_json.dart';

/// Reads the friend challenge JSON of the member API.
class FriendChallengeModel {
  const FriendChallengeModel._();

  static FriendChallengeSummary summary(Map<String, dynamic> j) => FriendChallengeSummary(
        id: jInt(j['id']) ?? 0,
        name: jStr(j['name']) ?? '',
        cover: jStr(j['cover']) ?? 'star',
        isTeams: jStr(j['format']) != 'solo',
        network: jStr(j['scope']) == 'network',
        stage: friendStageOf(jStr(j['stage'])),
        startsOn: jDate(j['starts_on']),
        endsOn: jDate(j['ends_on']),
        days: jInt(j['days']) ?? 0,
        dayNumber: jInt(j['day_number']),
        daysToStart: jInt(j['days_to_start']),
        teamsCount: jInt(j['teams_count']),
        playersCount: jInt(j['players_count']) ?? 0,
        cancelReason: jStr(j['cancel_reason']),
        isCreator: jBool(j['is_creator']),
        teamName: jStr(j['team_name']),
        myRank: jInt(j['my_rank']),
        iWon: jBool(j['i_won']),
        invitedBy: jStr(j['invited_by']),
        asCaptain: jBool(j['as_captain']),
      );

  static FriendRules rules(Map<String, dynamic> j) => FriendRules(
        network: jBool(j['network'], true),
        minDays: jInt(j['min_days']) ?? 3,
        maxDays: jInt(j['max_days']) ?? 30,
        teamMax: jInt(j['team_max']) ?? 8,
        soloMax: jInt(j['solo_max']) ?? 20,
        bonus: jInt(j['bonus']) ?? 3,
        maxCreated: jInt(j['max_created']) ?? 2,
        maxJoined: jInt(j['max_joined']) ?? 5,
      );

  static FriendChallengeList list(Map<String, dynamic> j) {
    final limits = jMap(j['limits']);
    return FriendChallengeList(
      invitations: jMaps(j['invitations']).map(summary).toList(),
      challenges: jMaps(j['challenges']).map(summary).toList(),
      rules: rules(jMap(j['rules'])),
      created: jInt(limits['created']) ?? 0,
      joined: jInt(limits['joined']) ?? 0,
    );
  }

  static FriendPlayer player(Map<String, dynamic> p) => FriendPlayer(
        memberId: jInt(p['member_id']) ?? 0,
        name: jStr(p['name']) ?? '',
        church: jStr(p['church']),
        points: jInt(p['points']) ?? 0,
        answeredToday: jBool(p['answered_today']),
        isCaptain: jBool(p['is_captain']),
        isMe: jBool(p['is_me']),
        nudged: jBool(p['nudged']),
        rank: jInt(p['rank']),
      );

  static FriendPending pending(Map<String, dynamic> p) => FriendPending(
        memberId: jInt(p['member_id']) ?? 0,
        name: jStr(p['name']) ?? '',
        church: jStr(p['church']),
        isCaptain: jBool(p['is_captain']),
      );

  static FriendTeam team(Map<String, dynamic> t) => FriendTeam(
        id: jInt(t['team_id']) ?? 0,
        rank: jInt(t['rank']) ?? 0,
        name: jStr(t['name']) ?? '',
        captainMemberId: jInt(t['captain_member_id']),
        disqualified: jBool(t['disqualified']),
        members: jMaps(t['members']).map(player).toList(),
        invited: jMaps(t['invited']).map(pending).toList(),
        average: jDouble(t['average']),
        bonus: jInt(t['bonus']) ?? 0,
        fullDays: jInt(t['full_days']) ?? 0,
        score: jDouble(t['score']),
        answeredToday: jInt(t['answered_today']) ?? 0,
        isMine: jBool(t['is_mine']),
        short: jBool(t['short']),
      );

  static FriendChallengeDetail detail(Map<String, dynamic> j) {
    final me = jMap(j['my']);
    final can = jMap(j['can']);
    final rules = jMap(j['rules']);
    return FriendChallengeDetail(
      summary: summary(j),
      creatorName: jStr(jMap(j['creator'])['name']) ?? '',
      creatorChurch: jStr(jMap(j['creator'])['church']),
      isCreator: jBool(j['is_creator']),
      me: FriendMe(
        status: jStr(me['status']) ?? 'invited',
        teamId: jInt(me['team_id']),
        teamName: jStr(me['team_name']),
        isCaptain: jBool(me['is_captain']),
        invitedBy: jStr(me['invited_by']) ?? '',
        asCaptain: jBool(me['as_captain']),
        rank: jInt(me['rank']),
        score: me['score'] == null ? null : jDouble(me['score']),
        gap: me['gap'] == null ? null : jDouble(me['gap']),
        aheadName: jStr(me['ahead_name']),
      ),
      rules: FriendChallengeModel.rules(rules),
      teamSize: jInt(rules['team_size']) ?? 6,
      maxParticipants: jInt(rules['max_participants']) ?? 20,
      bonus: jInt(rules['bonus']) ?? 3,
      can: FriendCan(
        inviteTeam: jBool(can['invite_team']),
        inviteCaptains: jBool(can['invite_captains']),
        invitePlayers: jBool(can['invite_players']),
        leave: jBool(can['leave']),
        cancel: jBool(can['cancel']),
        nudge: jBool(can['nudge']),
        rematch: jBool(can['rematch']),
        respond: jBool(can['respond']),
      ),
      teams: jMaps(j['teams']).map(team).toList(),
      players: jMaps(j['players']).map(player).toList(),
      pendingPlayers: jMaps(j['pending_players']).map(pending).toList(),
      pendingCaptains: jMaps(j['pending_captains']).map(pending).toList(),
      winnerName: jStr(j['winner_name']),
      iWon: jBool(j['i_won']),
    );
  }

  static FriendCandidate candidate(Map<String, dynamic> c) => FriendCandidate(
        memberId: jInt(c['member_id']) ?? 0,
        name: jStr(c['name']) ?? '',
        church: jStr(c['church']),
        streak: jInt(c['streak']) ?? 0,
        available: jBool(c['available'], true),
      );

  static FriendsProgress progress(Map<String, dynamic> j) => FriendsProgress(
        invitations: jInt(j['invitations']) ?? 0,
        ongoing: jInt(j['ongoing']) ?? 0,
        featured: j['featured'] is Map<String, dynamic> ? summary(j['featured'] as Map<String, dynamic>) : null,
        featuredIsInvitation: jBool(j['featured_is_invitation']),
      );

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static Map<String, dynamic> draftJson(FriendChallengeDraft d, List<int> memberIds, List<int> captainIds) => {
        'name': d.name.trim(),
        'cover': d.cover,
        'format': d.isTeams ? 'teams' : 'solo',
        'scope': d.network ? 'network' : 'church',
        'starts_on': _day(d.startsOn),
        'ends_on': _day(d.endsOn),
        if (d.isTeams) 'team_size': d.teamSize,
        if (d.isTeams) 'team_name': d.teamName.trim(),
        if (!d.isTeams) 'max_participants': d.maxParticipants,
        'member_ids': memberIds,
        if (d.isTeams) 'captain_ids': captainIds,
      };
}
