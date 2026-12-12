import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../domain/entities/word_search_ranking.dart';
import '../../models/word_search_ranking_model.dart';

/// The last ranking the member saw on this device, one per period and scope:
/// shown at once when the screen opens, and the starting point of the
/// animation when the new one arrives.
@lazySingleton
class WordSearchRankingCache {
  const WordSearchRankingCache();

  static String _key(WordSearchRankPeriod period, WordSearchRankScope scope) =>
      'word_search_ranking_${period.name}_${scope.name}';

  Future<WordSearchLeaderboard?> read(WordSearchRankPeriod period, WordSearchRankScope scope) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key(period, scope));
      if (raw == null) return null;
      final board = WordSearchRankingModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      // A weekly ranking from an earlier week starts over.
      final resets = board.resetsAt;
      if (resets != null && !DateTime.now().isBefore(resets)) return null;
      return board;
    } catch (_) {
      return null;
    }
  }

  Future<void> save(WordSearchLeaderboard board) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key(board.period, board.scope), jsonEncode(WordSearchRankingModel.toJson(board)));
    } catch (_) {}
  }
}
