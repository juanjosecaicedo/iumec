import '../entities/friend_challenge.dart';

/// Friend challenges the member creates and plays.
abstract class FriendChallengeRepository {
  Future<FriendChallengeList> getChallenges();

  Future<FriendChallengeDetail> getChallenge(int id);

  Future<FriendChallengeDetail> create(FriendChallengeDraft draft, List<int> memberIds, List<int> captainIds);

  /// Members to invite by name; [network] searches every church.
  Future<List<FriendCandidate>> search(String q, {int? challengeId, bool network = false});

  Future<FriendChallengeDetail> invite(int id, List<int> memberIds, {bool asCaptains = false});

  /// Null after declining.
  Future<FriendChallengeDetail?> respond(int id, {required bool accept, String? teamName});

  Future<void> leave(int id);

  Future<FriendChallengeDetail> nudge(int id, int memberId);

  Future<void> report(int id, {int? teamId});

  Future<FriendChallengeDetail> rematch(int id);
}
