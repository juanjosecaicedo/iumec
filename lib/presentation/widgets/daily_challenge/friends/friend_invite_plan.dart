import '../../../../domain/entities/friend_challenge.dart';
import 'friend_seats.dart';

/// Who is being invited, for a new challenge ([draft]) or one that is already
/// forming ([detail]), and what each side holds.
class FriendInvitePlan {
  final FriendChallengeDraft? draft;
  final FriendChallengeDetail? detail;
  final Map<int, String> team;
  final Map<int, String> rivals;

  const FriendInvitePlan({this.draft, this.detail, required this.team, required this.rivals});

  bool get isTeams => draft?.isTeams ?? detail?.summary.isTeams ?? true;
  bool get network => draft?.network ?? detail?.summary.network ?? false;
  String get cover => draft?.cover ?? detail?.summary.cover ?? 'star';
  String get name => draft?.name ?? detail?.summary.name ?? '';
  String get teamName => detail?.myTeam?.name ?? draft?.teamName ?? '';

  bool get canTeam => draft != null || (detail?.can.inviteTeam ?? false) || (detail?.can.invitePlayers ?? false);
  bool get canRivals => isTeams && (draft != null || (detail?.can.inviteCaptains ?? false));

  /// How many fit in the team, or in the whole challenge without teams.
  int get limit => isTeams ? (draft?.teamSize ?? detail?.teamSize ?? 6) : (draft?.maxParticipants ?? detail?.maxParticipants ?? 20);

  int get total => team.length + rivals.length;

  /// The member, who already is in and who was just picked.
  List<FriendSeat> get teamSeats {
    final players = (isTeams ? detail?.myTeam?.members : detail?.players) ?? const <FriendPlayer>[];
    final waiting = (isTeams ? detail?.myTeam?.invited : detail?.pendingPlayers) ?? const <FriendPending>[];
    return [
      (id: 0, name: '', isMe: true, waiting: false),
      for (final p in players)
        if (!p.isMe) (id: p.memberId, name: p.name, isMe: false, waiting: false),
      for (final p in waiting) (id: p.memberId, name: p.name, isMe: false, waiting: true),
      for (final e in team.entries) (id: e.key, name: e.value, isMe: false, waiting: false),
    ];
  }

  /// The captains of the other teams, in or invited.
  List<FriendSeat> get rivalSeats => [
        for (final t in detail?.teams ?? const <FriendTeam>[])
          if (!t.isMine) (id: t.captainMemberId ?? -t.id, name: t.captainName.isEmpty ? t.name : t.captainName, isMe: false, waiting: false),
        for (final p in detail?.pendingCaptains ?? const <FriendPending>[]) (id: p.memberId, name: p.name, isMe: false, waiting: true),
        for (final e in rivals.entries) (id: e.key, name: e.value, isMe: false, waiting: false),
      ];

  /// The team is complete: nobody else fits.
  bool get full => teamSeats.length >= limit;
}
