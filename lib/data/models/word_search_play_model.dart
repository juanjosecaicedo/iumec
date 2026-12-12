import 'word_search_ranking_model.dart';
import '../../domain/entities/word_search_play.dart';
import 'daily_challenge_json.dart';
import 'word_search_model.dart';

/// Reads a started level, a hint and a level result.
class WordSearchPlayModel {
  const WordSearchPlayModel._();

  static WordSearchAttemptStart start(Map<String, dynamic> json) {
    final level = jMap(json['level']);
    return WordSearchAttemptStart(
      attemptId: jStr(json['attempt_id']) ?? '',
      bestStars: jInt(json['best_stars']) ?? 0,
      puzzle: WordSearchPuzzle(
        id: jInt(level['id']) ?? 0,
        number: jInt(level['number']) ?? 0,
        title: jStr(level['title']) ?? '',
        reference: jStr(level['reference']),
        worldTitle: jStr(level['world_title']),
        difficulty: jStr(level['difficulty']) ?? 'easy',
        size: jInt(level['size']) ?? 0,
        grid: (level['grid'] as List? ?? const []).map((r) => r.toString()).toList(),
        words: jMaps(level['words'])
            .map((w) => WordSearchWordItem(
                  word: jStr(w['word']) ?? '',
                  display: jStr(w['display']) ?? '',
                  reference: jStr(w['reference']),
                  verseText: jStr(w['verse_text']),
                ))
            .toList(),
        hiddenPattern: level['hidden_pattern'] is List
            ? (level['hidden_pattern'] as List).map((n) => jInt(n) ?? 0).toList()
            : null,
        expectedSeconds: jInt(level['expected_seconds']) ?? 60,
        hintCosts: (level['hint_costs'] as List? ?? const []).map((n) => jInt(n) ?? 0).toList(),
      ),
    );
  }

  static WordSearchHint hint(Map<String, dynamic> json) {
    final zone = json['zone'] is Map<String, dynamic> ? json['zone'] as Map<String, dynamic> : null;
    return WordSearchHint(
      word: jStr(json['word']) ?? '',
      step: jInt(json['step']) ?? 1,
      cost: jInt(json['cost']) ?? 0,
      zone: zone == null
          ? null
          : (
              rowFrom: jInt(zone['row_from']) ?? 0,
              rowTo: jInt(zone['row_to']) ?? 0,
              colFrom: jInt(zone['col_from']) ?? 0,
              colTo: jInt(zone['col_to']) ?? 0,
            ),
      cells: WordSearchModel.cells(json['cells']),
    );
  }

  static WordSearchLevelResult result(Map<String, dynamic> json) {
    final hidden = json['hidden'] is Map<String, dynamic> ? json['hidden'] as Map<String, dynamic> : null;
    return WordSearchLevelResult(
      stars: jInt(json['stars']) ?? 1,
      points: jInt(json['points']) ?? 0,
      durationMs: jInt(json['duration_ms']) ?? 0,
      hintsUsed: jInt(json['hints_used']) ?? 0,
      improved: jBool(json['improved']),
      bestStars: jInt(jMap(json['best'])['stars']) ?? 0,
      hidden: hidden == null
          ? null
          : WordSearchHidden(
              message: jStr(hidden['message']) ?? '',
              reference: jStr(hidden['reference']),
              solved: jBool(hidden['solved']),
            ),
      verses: jMaps(json['verses'])
          .map((v) => WordSearchVerse(
                display: jStr(v['display']) ?? '',
                reference: jStr(v['reference']),
                verseText: jStr(v['verse_text']),
              ))
          .toList(),
      totalStars: jInt(json['total_stars']) ?? 0,
      next: json['next'] is Map<String, dynamic> ? WordSearchModel.levelRef(json['next'] as Map<String, dynamic>) : null,
      ranking: WordSearchRankingModel.place(json['ranking']),
    );
  }
}
