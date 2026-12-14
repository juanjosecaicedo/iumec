import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/daily_challenge.dart';
import '../../domain/entities/daily_challenge_ranking.dart';
import '../../domain/usecases/get_daily_challenge_history_usecase.dart';
import '../../domain/usecases/get_daily_challenge_question_usecase.dart';
import '../../domain/usecases/get_daily_challenge_ranking_usecase.dart';
import 'daily_challenge_rank_motion.dart';
import 'safe_notifier_mixin.dart';

/// Ranking, earlier days and the practice question being answered. When a
/// ranking arrives, [rankMotion] says how the member's place changed since
/// they last saw it and [rankMotionId] goes up so the screen plays it.
@lazySingleton
class DailyChallengeExtrasProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetDailyChallengeRankingUseCase _getRanking;
  final SetDailyChallengeRankingVisibilityUseCase _setVisibility;
  final GetDailyChallengeHistoryUseCase _getHistory;
  final GetDailyChallengeQuestionUseCase _getQuestion;

  DailyChallengeExtrasProvider(this._getRanking, this._setVisibility, this._getHistory, this._getQuestion);

  String _period = 'week';
  DailyChallengeRanking? _ranking;
  bool _rankingLoading = false;
  String? _rankingError;
  ChallengeRankMotion? _rankMotion;
  int _rankMotionId = 0;
  bool _savingVisibility = false;

  final List<DailyChallengeHistoryDay> _history = [];
  int _historyPage = 0;
  bool _historyHasMore = true;
  bool _historyLoading = false;
  String? _historyError;

  String get period => _period;
  DailyChallengeRanking? get ranking => _ranking;
  bool get rankingLoading => _rankingLoading;
  String? get rankingError => _rankingError;
  ChallengeRankMotion? get rankMotion => _rankMotion;
  int get rankMotionId => _rankMotionId;
  bool get savingVisibility => _savingVisibility;

  List<DailyChallengeHistoryDay> get history => List.unmodifiable(_history);
  bool get historyHasMore => _historyHasMore;
  bool get historyLoading => _historyLoading;
  String? get historyError => _historyError;

  Future<void> loadRanking([String? period]) async {
    final p = period ?? _period;
    _period = p;
    _rankingLoading = true;
    _rankingError = null;
    _rankMotion = null;
    notifyListeners();
    try {
      final fresh = await _getRanking(period: p);
      if (p != _period) return;
      _ranking = fresh;
      _rankMotion = ChallengeRankMotion.of(fresh);
      if (_rankMotion != null) _rankMotionId++;
    } on Failure catch (f) {
      if (p == _period) _rankingError = f.message;
    } catch (_) {
      if (p == _period) _rankingError = 'Error inesperado al cargar el ranking.';
    } finally {
      if (p == _period) {
        _rankingLoading = false;
        notifyListeners();
      }
    }
  }

  /// Shows or hides the member in the ranking, then reloads it. Returns an
  /// error message when it could not be saved.
  Future<String?> setRankingHidden(bool hidden) async {
    if (_savingVisibility) return null;
    _savingVisibility = true;
    notifyListeners();
    try {
      await _setVisibility(hidden: hidden);
      await loadRanking();
      return null;
    } on Failure catch (f) {
      return f.message;
    } catch (_) {
      return 'No pudimos guardar tu preferencia.';
    } finally {
      _savingVisibility = false;
      notifyListeners();
    }
  }

  Future<void> loadHistory({bool reset = false}) async {
    if (_historyLoading || (!reset && !_historyHasMore)) return;
    if (reset) {
      _history.clear();
      _historyPage = 0;
      _historyHasMore = true;
    }
    _historyLoading = true;
    _historyError = null;
    notifyListeners();
    try {
      final page = await _getHistory(page: _historyPage + 1);
      _history.addAll(page.days);
      _historyPage = page.page;
      _historyHasMore = page.hasMore;
    } on Failure catch (f) {
      _historyError = f.message;
    } catch (_) {
      _historyError = 'Error inesperado al cargar los retos anteriores.';
    } finally {
      _historyLoading = false;
      notifyListeners();
    }
  }

  /// Fresh copy of one question, e.g. after practicing it.
  Future<DailyChallengeQuestion?> refreshQuestion(int questionId) async {
    try {
      final question = await _getQuestion(questionId);
      for (final day in _history) {
        final index = day.questions.indexWhere((q) => q.id == questionId);
        if (index >= 0) day.questions[index] = question;
      }
      notifyListeners();
      return question;
    } catch (_) {
      return null;
    }
  }
}
