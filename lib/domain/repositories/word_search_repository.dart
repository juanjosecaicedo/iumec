import '../entities/word_search_map.dart';
import '../entities/word_search_play.dart';

abstract class WordSearchRepository {
  /// Totals, the level to continue with and every world.
  Future<WordSearchMap> getMap();

  Future<WordSearchWorldLevels> getWorld(int worldId);

  /// Opens a level: the grid and words, without their positions.
  Future<WordSearchAttemptStart> start(int levelId);

  /// The next hint for [word]: its area, then its first letter, then the word.
  Future<WordSearchHint> hint(String attemptId, String word);

  Future<WordSearchLevelResult> complete({
    required String attemptId,
    required List<WordSearchFound> found,
    String? hiddenAnswer,
    required int durationMs,
  });
}
