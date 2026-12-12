import 'package:injectable/injectable.dart';
import '../../domain/entities/word_search_map.dart';
import '../../domain/entities/word_search_play.dart';
import '../../domain/entities/word_search_ranking.dart';
import '../../domain/repositories/word_search_repository.dart';
import '../sources/remote/word_search_remote_data_source.dart';

@LazySingleton(as: WordSearchRepository)
class WordSearchRepositoryImpl implements WordSearchRepository {
  final WordSearchRemoteDataSource _remote;
  const WordSearchRepositoryImpl(this._remote);

  @override
  Future<WordSearchMap> getMap() => _remote.getMap();

  @override
  Future<WordSearchWorldLevels> getWorld(int worldId) => _remote.getWorld(worldId);

  @override
  Future<WordSearchLeaderboard> getLeaderboard(WordSearchRankPeriod period, WordSearchRankScope scope) =>
      _remote.getLeaderboard(period, scope);

  @override
  Future<bool> setRankingVisibility({required bool hidden}) => _remote.setRankingVisibility(hidden: hidden);

  @override
  Future<WordSearchAttemptStart> start(int levelId) => _remote.start(levelId);

  @override
  Future<WordSearchHint> hint(String attemptId, String word) => _remote.hint(attemptId, word);

  @override
  Future<WordSearchLevelResult> complete({
    required String attemptId,
    required List<WordSearchFound> found,
    String? hiddenAnswer,
    required int durationMs,
  }) =>
      _remote.complete(attemptId: attemptId, found: found, hiddenAnswer: hiddenAnswer, durationMs: durationMs);
}
