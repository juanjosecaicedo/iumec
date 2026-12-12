import 'package:injectable/injectable.dart';
import '../entities/word_search_map.dart';
import '../entities/word_search_play.dart';
import '../entities/word_search_ranking.dart';
import '../repositories/word_search_repository.dart';

@lazySingleton
class GetWordSearchMapUseCase {
  final WordSearchRepository _repository;
  const GetWordSearchMapUseCase(this._repository);

  Future<WordSearchMap> call() => _repository.getMap();
}

@lazySingleton
class GetWordSearchWorldUseCase {
  final WordSearchRepository _repository;
  const GetWordSearchWorldUseCase(this._repository);

  Future<WordSearchWorldLevels> call(int worldId) => _repository.getWorld(worldId);
}

@lazySingleton
class StartWordSearchLevelUseCase {
  final WordSearchRepository _repository;
  const StartWordSearchLevelUseCase(this._repository);

  Future<WordSearchAttemptStart> call(int levelId) => _repository.start(levelId);
}

@lazySingleton
class GetWordSearchHintUseCase {
  final WordSearchRepository _repository;
  const GetWordSearchHintUseCase(this._repository);

  Future<WordSearchHint> call(String attemptId, String word) => _repository.hint(attemptId, word);
}

@lazySingleton
class CompleteWordSearchLevelUseCase {
  final WordSearchRepository _repository;
  const CompleteWordSearchLevelUseCase(this._repository);

  Future<WordSearchLevelResult> call({
    required String attemptId,
    required List<WordSearchFound> found,
    String? hiddenAnswer,
    required int durationMs,
  }) =>
      _repository.complete(attemptId: attemptId, found: found, hiddenAnswer: hiddenAnswer, durationMs: durationMs);
}

@lazySingleton
class GetWordSearchLeaderboardUseCase {
  final WordSearchRepository _repository;
  const GetWordSearchLeaderboardUseCase(this._repository);

  Future<WordSearchLeaderboard> call(WordSearchRankPeriod period, WordSearchRankScope scope) =>
      _repository.getLeaderboard(period, scope);
}

@lazySingleton
class SetWordSearchRankingVisibilityUseCase {
  final WordSearchRepository _repository;
  const SetWordSearchRankingVisibilityUseCase(this._repository);

  Future<bool> call({required bool hidden}) => _repository.setRankingVisibility(hidden: hidden);
}
