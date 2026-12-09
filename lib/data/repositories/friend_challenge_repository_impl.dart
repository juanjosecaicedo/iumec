import 'package:injectable/injectable.dart';
import '../../domain/entities/friend_challenge.dart';
import '../../domain/repositories/friend_challenge_repository.dart';
import '../sources/remote/friend_challenge_remote_data_source.dart';

@LazySingleton(as: FriendChallengeRepository)
class FriendChallengeRepositoryImpl implements FriendChallengeRepository {
  final FriendChallengeRemoteDataSource _remote;
  const FriendChallengeRepositoryImpl(this._remote);

  @override
  Future<FriendChallengeList> getChallenges() => _remote.list();

  @override
  Future<FriendChallengeDetail> getChallenge(int id) => _remote.detail(id);

  @override
  Future<FriendChallengeDetail> create(FriendChallengeDraft draft, List<int> memberIds, List<int> captainIds) =>
      _remote.create(draft, memberIds, captainIds);

  @override
  Future<List<FriendCandidate>> search(String q, {int? challengeId, bool network = false}) =>
      _remote.search(q, challengeId: challengeId, network: network);

  @override
  Future<FriendChallengeDetail> invite(int id, List<int> memberIds, {bool asCaptains = false}) =>
      _remote.invite(id, memberIds, asCaptains: asCaptains);

  @override
  Future<FriendChallengeDetail?> respond(int id, {required bool accept, String? teamName}) =>
      _remote.respond(id, accept: accept, teamName: teamName);

  @override
  Future<void> leave(int id) => _remote.leave(id);

  @override
  Future<FriendChallengeDetail> nudge(int id, int memberId) => _remote.nudge(id, memberId);

  @override
  Future<void> report(int id, {int? teamId}) => _remote.report(id, teamId: teamId);

  @override
  Future<FriendChallengeDetail> rematch(int id) => _remote.rematch(id);
}
