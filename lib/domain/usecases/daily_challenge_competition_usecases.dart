import 'package:injectable/injectable.dart';
import '../entities/daily_challenge_competition.dart';
import '../repositories/daily_challenge_competition_repository.dart';

@lazySingleton
class GetChallengeCompetitionUseCase {
  final DailyChallengeCompetitionRepository _repository;
  const GetChallengeCompetitionUseCase(this._repository);

  Future<ChallengeCompetitionDetail> call(int id) => _repository.getCompetition(id);
}

@lazySingleton
class ApplyToChallengeCompetitionUseCase {
  final DailyChallengeCompetitionRepository _repository;
  const ApplyToChallengeCompetitionUseCase(this._repository);

  Future<ChallengeCompetitionDetail> call(int id, {String? pitch, int? unitId}) => _repository.apply(id, pitch: pitch, unitId: unitId);

  Future<ChallengeCompetitionDetail> withdraw(int id) => _repository.withdraw(id);
}

@lazySingleton
class VoteInChallengeCompetitionUseCase {
  final DailyChallengeCompetitionRepository _repository;
  const VoteInChallengeCompetitionUseCase(this._repository);

  Future<ChallengeCompetitionDetail> call(int id, int candidateId, {required bool add}) => _repository.vote(id, candidateId, add: add);
}

@lazySingleton
class ChallengeCompetitionRoundUseCase {
  final DailyChallengeCompetitionRepository _repository;
  const ChallengeCompetitionRoundUseCase(this._repository);

  Future<CompetitionRound> call(int id) => _repository.getRound(id);

  Future<CompetitionRound> answer(int id, int questionId, {int? optionIndex, List<String>? words}) =>
      _repository.answer(id, questionId, optionIndex: optionIndex, words: words);
}
