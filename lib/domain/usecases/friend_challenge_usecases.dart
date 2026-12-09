import 'package:injectable/injectable.dart';
import '../entities/friend_challenge.dart';
import '../repositories/friend_challenge_repository.dart';

@lazySingleton
class GetFriendChallengesUseCase {
  final FriendChallengeRepository _repository;
  const GetFriendChallengesUseCase(this._repository);

  Future<FriendChallengeList> call() => _repository.getChallenges();

  Future<FriendChallengeDetail> detail(int id) => _repository.getChallenge(id);
}

/// Create a challenge, invite, answer invitations, leave and ask for a rematch.
@lazySingleton
class ManageFriendChallengeUseCase {
  final FriendChallengeRepository _repository;
  const ManageFriendChallengeUseCase(this._repository);

  Future<FriendChallengeDetail> create(FriendChallengeDraft draft, List<int> memberIds, List<int> captainIds) =>
      _repository.create(draft, memberIds, captainIds);

  Future<FriendChallengeDetail> invite(int id, List<int> memberIds, {bool asCaptains = false}) =>
      _repository.invite(id, memberIds, asCaptains: asCaptains);

  Future<FriendChallengeDetail?> respond(int id, {required bool accept, String? teamName}) =>
      _repository.respond(id, accept: accept, teamName: teamName);

  Future<void> leave(int id) => _repository.leave(id);

  Future<FriendChallengeDetail> rematch(int id) => _repository.rematch(id);
}

/// Search members, nudge a teammate and report a name.
@lazySingleton
class FriendChallengeSocialUseCase {
  final FriendChallengeRepository _repository;
  const FriendChallengeSocialUseCase(this._repository);

  Future<List<FriendCandidate>> search(String q, {int? challengeId, bool network = false}) =>
      _repository.search(q, challengeId: challengeId, network: network);

  Future<FriendChallengeDetail> nudge(int id, int memberId) => _repository.nudge(id, memberId);

  Future<void> report(int id, {int? teamId}) => _repository.report(id, teamId: teamId);
}
