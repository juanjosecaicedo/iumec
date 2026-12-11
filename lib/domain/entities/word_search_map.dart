/// The Bible word search map: the member's totals, the level to continue with
/// and the worlds in play order. Levels are open: each one completed is one
/// more level, played whenever the member wants.
class WordSearchMap {
  final WordSearchStats stats;
  final WordSearchLevelRef? next;
  final int? currentWorldId;
  final List<WordSearchWorldSummary> worlds;

  /// Automatic levels after the curated worlds, when the member reached them.
  final List<WordSearchLevelNode>? endless;

  const WordSearchMap({
    required this.stats,
    required this.next,
    required this.currentWorldId,
    required this.worlds,
    required this.endless,
  });
}

class WordSearchStats {
  final int totalStars;
  final int possibleStars;
  final int completedLevels;
  final int? currentNumber;

  const WordSearchStats({
    required this.totalStars,
    required this.possibleStars,
    required this.completedLevels,
    required this.currentNumber,
  });
}

/// A level to open: its number, world and whether the member can play it now.
class WordSearchLevelRef {
  final int id;
  final int number;
  final String title;
  final int? worldId;
  final String? worldTitle;
  final String difficulty;
  final bool playable;

  /// Stars still missing to enter its world (0 when it is open).
  final int starsMissing;

  const WordSearchLevelRef({
    required this.id,
    required this.number,
    required this.title,
    required this.worldId,
    required this.worldTitle,
    required this.difficulty,
    required this.playable,
    required this.starsMissing,
  });
}

enum WordSearchWorldState { completed, current, open, locked }

class WordSearchWorldSummary {
  final int id;
  final int order;
  final String title;
  final String? description;
  final String? reference;
  final int firstNumber;
  final int lastNumber;
  final int levelsCount;
  final int completedCount;
  final int stars;
  final int starsRequired;
  final int starsMissing;
  final WordSearchWorldState state;

  const WordSearchWorldSummary({
    required this.id,
    required this.order,
    required this.title,
    required this.description,
    required this.reference,
    required this.firstNumber,
    required this.lastNumber,
    required this.levelsCount,
    required this.completedCount,
    required this.stars,
    required this.starsRequired,
    required this.starsMissing,
    required this.state,
  });
}

enum WordSearchNodeState { completed, next, locked }

/// One level on the map path.
class WordSearchLevelNode {
  final int id;
  final int number;
  final String title;
  final int stars;
  final WordSearchNodeState state;

  const WordSearchLevelNode({
    required this.id,
    required this.number,
    required this.title,
    required this.stars,
    required this.state,
  });
}

class WordSearchWorldLevels {
  final WordSearchWorldSummary world;
  final List<WordSearchLevelNode> levels;

  const WordSearchWorldLevels({required this.world, required this.levels});
}
