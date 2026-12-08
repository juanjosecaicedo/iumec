import 'package:injectable/injectable.dart';
import '../entities/daily_challenge_summary.dart';
import '../repositories/daily_challenge_repository.dart';

@lazySingleton
class SubmitDailyChallengeAnswerUseCase {
  final DailyChallengeRepository _repository;
  const SubmitDailyChallengeAnswerUseCase(this._repository);

  Future<DailyChallengeAnswerResult> call({
    required int questionId,
    int? optionId,
    List<String>? words,
  }) =>
      _repository.submitAnswer(questionId: questionId, optionId: optionId, words: words);
}
