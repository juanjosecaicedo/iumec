import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/daily_challenge.dart';
import '../../domain/entities/daily_challenge_ranking.dart';
import '../../domain/usecases/get_daily_challenge_history_usecase.dart';
import '../../domain/usecases/get_daily_challenge_question_usecase.dart';
import '../../domain/usecases/get_daily_challenge_ranking_usecase.dart';
import 'safe_notifier_mixin.dart';

/// Ranking, earlier days and the practice question being answered.
@lazySingleton
class DailyChallengeExtrasProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetDailyChallengeRankingUseCase _getRanking;
  final GetDailyChallengeHistoryUseCase _getHistory;
  final GetDailyChallengeQuestionUseCase _getQuestion;

  DailyChallengeExtrasProvider(this._getRanking, this._getHistory, this._getQuestion);

  String _period = 'month';
  DailyChallengeRanking? _ranking;
  bool _rankingLoading = false;
  String? _rankingError;

  final List<DailyChallengeHistoryDay> _history = [];
  int _historyPage = 0;
  bool _historyHasMore = true;
  bool _historyLoading = false;
  String? _historyError;

  String get period => _period;
  DailyChallengeRanking? get ranking => _ranking;
  bool get rankingLoading => _rankingLoading;
  String? get rankingError => _rankingError;

  List<DailyChallengeHistoryDay> get history => List.unmodifiable(_history);
  bool get historyHasMore => _historyHasMore;
  bool get historyLoading => _historyLoading;
  String? get historyError => _historyError;

  Future<void> loadRanking([String? period]) async {
    _period = period ?? _period;
    _rankingLoading = true;
    _rankingError = null;
    notifyListeners();
    try {
      _ranking = await _getRanking(period: _period);
    } on Failure catch (f) {
      _rankingError = f.message;
    } catch (_) {
      _rankingError = 'Error inesperado al cargar el ranking.';
    } finally {
      _rankingLoading = false;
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
