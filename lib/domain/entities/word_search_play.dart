import 'word_search_map.dart';
import 'word_search_ranking.dart';

/// A cell of the grid, counted from the top-left corner.
class GridCell {
  final int row;
  final int col;
  const GridCell(this.row, this.col);

  @override
  bool operator ==(Object other) => other is GridCell && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);

  List<int> toJson() => [row, col];
}

class WordSearchWordItem {
  /// Letters in the grid (no accents).
  final String word;

  /// How the word is shown, with accents.
  final String display;
  final String? reference;
  final String? verseText;

  const WordSearchWordItem({required this.word, required this.display, this.reference, this.verseText});
}

/// A level handed out to play: the grid and the words, not where they are.
class WordSearchPuzzle {
  final int id;
  final int number;
  final String title;
  final String? reference;
  final String? worldTitle;
  final String difficulty;
  final int size;
  final List<String> grid;
  final List<WordSearchWordItem> words;

  /// Length of each word of the hidden message, or null when it has none.
  final List<int>? hiddenPattern;
  final int expectedSeconds;
  final List<int> hintCosts;

  const WordSearchPuzzle({
    required this.id,
    required this.number,
    required this.title,
    required this.reference,
    required this.worldTitle,
    required this.difficulty,
    required this.size,
    required this.grid,
    required this.words,
    required this.hiddenPattern,
    required this.expectedSeconds,
    required this.hintCosts,
  });

  /// Grid letters are A–Z and Ñ, one UTF-16 unit each, so indexing the row is safe.
  String letterAt(GridCell cell) => grid[cell.row][cell.col];
}

class WordSearchAttemptStart {
  final String attemptId;
  final WordSearchPuzzle puzzle;
  final int bestStars;

  const WordSearchAttemptStart({required this.attemptId, required this.puzzle, required this.bestStars});
}

/// A hint: step 1 is the area, 2 the first letter, 3 the whole word.
class WordSearchHint {
  final String word;
  final int step;
  final int cost;
  final ({int rowFrom, int rowTo, int colFrom, int colTo})? zone;
  final List<GridCell> cells;

  const WordSearchHint({
    required this.word,
    required this.step,
    required this.cost,
    required this.zone,
    required this.cells,
  });
}

/// A word as the member found it: the cells of its first and last letter.
class WordSearchFound {
  final String word;
  final GridCell start;
  final GridCell end;

  const WordSearchFound({required this.word, required this.start, required this.end});
}

class WordSearchVerse {
  final String display;
  final String? reference;
  final String? verseText;

  const WordSearchVerse({required this.display, required this.reference, required this.verseText});
}

class WordSearchHidden {
  final String message;
  final String? reference;
  final bool solved;

  const WordSearchHidden({required this.message, required this.reference, required this.solved});
}

class WordSearchLevelResult {
  /// This week's place in the member's church; null when hidden or unranked.
  final WordSearchRankPlace? ranking;
  final int stars;
  final int points;
  final int durationMs;
  final int hintsUsed;
  final bool improved;
  final int bestStars;
  final WordSearchHidden? hidden;
  final List<WordSearchVerse> verses;
  final int totalStars;
  final WordSearchLevelRef? next;

  const WordSearchLevelResult({
    required this.stars,
    required this.points,
    required this.durationMs,
    required this.hintsUsed,
    required this.improved,
    required this.bestStars,
    required this.hidden,
    required this.verses,
    required this.totalStars,
    required this.next,
    this.ranking,
  });
}
