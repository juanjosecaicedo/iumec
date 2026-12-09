import 'package:injectable/injectable.dart';
import '../../domain/entities/daily_challenge_competition.dart';
import '../../domain/repositories/daily_challenge_competition_repository.dart';
import '../sources/remote/daily_challenge_competition_remote_data_source.dart';

@LazySingleton(as: DailyChallengeCompetitionRepository)
class DailyChallengeCompetitionRepositoryImpl implements DailyChallengeCompetitionRepository {
  final DailyChallengeCompetitionRemoteDataSource _remote;
  const DailyChallengeCompetitionRepositoryImpl(this._remote);

  @override
  Future<List<ChallengeCompetition>> getCompetitions() => _remote.list();

  @override
  Future<ChallengeCompetitionDetail> getCompetition(int id) => _remote.detail(id);

  @override
  Future<ChallengeCompetitionDetail> apply(int id, {String? pitch, int? unitId}) => _remote.apply(id, pitch: pitch, unitId: unitId);

  @override
  Future<ChallengeCompetitionDetail> withdraw(int id) => _remote.withdraw(id);

  @override
  Future<ChallengeCompetitionDetail> vote(int id, int candidateId, {required bool add}) => _remote.vote(id, candidateId, add: add);

  @override
  Future<CompetitionRound> getRound(int id) => _remote.round(id);

  @override
  Future<CompetitionRound> answer(int id, int questionId, {int? optionIndex, List<String>? words}) =>
      _remote.answer(id, questionId, optionIndex: optionIndex, words: words);
}
