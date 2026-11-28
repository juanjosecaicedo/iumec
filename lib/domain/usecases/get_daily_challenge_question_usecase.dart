import 'package:injectable/injectable.dart';
import '../entities/daily_challenge.dart';
import '../repositories/daily_challenge_repository.dart';

@lazySingleton
class GetDailyChallengeQuestionUseCase {
  final DailyChallengeRepository _repository;
  const GetDailyChallengeQuestionUseCase(this._repository);

  Future<DailyChallengeQuestion> call(int questionId) =>
      _repository.getQuestion(questionId);
}
