import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../data/sources/local/word_search_ranking_cache.dart';
import '../../domain/entities/word_search_ranking.dart';
import '../../domain/usecases/word_search_usecases.dart';
import 'safe_notifier_mixin.dart';
import 'word_search_rank_motion.dart';

/// The word search ranking on screen. The ranking last seen on this device
/// shows at once; when the new one arrives, [motion] says how the member's
/// place changed and [motionId] goes up so the screen plays the animation.
@injectable
class WordSearchRankingProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetWordSearchLeaderboardUseCase _getLeaderboard;
  final SetWordSearchRankingVisibilityUseCase _setVisibility;
  final WordSearchRankingCache _cache;

  WordSearchRankingProvider(this._getLeaderboard, this._setVisibility, this._cache);

  WordSearchRankPeriod period = WordSearchRankPeriod.week;
  WordSearchRankScope scope = WordSearchRankScope.church;
  WordSearchLeaderboard? board;
  WordSearchRankMotion? motion;
  int motionId = 0;
  bool loading = false;
  String? error;
  bool savingVisibility = false;

  /// Shows or hides the member in every ranking, then reloads the one on screen.
  /// Returns an error message when it could not be saved.
  Future<String?> setHidden(bool hidden) async {
    if (savingVisibility) return null;
    savingVisibility = true;
    notifyListeners();
    try {
      await _setVisibility(hidden: hidden);
      await load();
      return null;
    } on Failure catch (f) {
      return f.message;
    } catch (_) {
      return 'No pudimos guardar tu preferencia.';
    } finally {
      savingVisibility = false;
      notifyListeners();
    }
  }

  void setPeriod(WordSearchRankPeriod value) {
    if (value == period) return;
    period = value;
    load();
  }

  void setScope(WordSearchRankScope value) {
    if (value == scope) return;
    scope = value;
    load();
  }

  Future<void> load() async {
    final (p, s) = (period, scope);
    bool stale() => p != period || s != scope;

    final cached = await _cache.read(p, s);
    if (stale()) return;
    board = cached;
    motion = null;
    loading = true;
    error = null;
    notifyListeners();

    try {
      final fresh = await _getLeaderboard(p, s);
      if (stale()) return;
      motion = WordSearchRankMotion.between(cached, fresh);
      if (motion != null) motionId++;
      board = fresh;
      await _cache.save(fresh);
    } on Failure catch (f) {
      if (!stale()) error = f.message;
    } catch (_) {
      if (!stale()) error = null;
    } finally {
      if (!stale()) {
        loading = false;
        notifyListeners();
      }
    }
  }
}
