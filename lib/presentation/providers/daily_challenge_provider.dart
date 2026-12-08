import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/daily_challenge.dart';
import '../../domain/entities/daily_challenge_summary.dart';
import '../../domain/usecases/get_daily_challenge_stats_usecase.dart';
import '../../domain/usecases/get_daily_challenge_today_usecase.dart';
import '../../domain/usecases/submit_daily_challenge_answer_usecase.dart';
import 'safe_notifier_mixin.dart';

/// Today's questions, the member's totals and answering a question.
@lazySingleton
class DailyChallengeProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetDailyChallengeTodayUseCase _getToday;
  final GetDailyChallengeStatsUseCase _getStats;
  final SubmitDailyChallengeAnswerUseCase _submitAnswer;

  DailyChallengeProvider(this._getToday, this._getStats, this._submitAnswer);

  DailyChallengeToday? _today;
  DailyChallengeStats? _stats;
  bool _loading = false;
  String? _error;
  bool _submitting = false;
  String? _submitError;
  DailyChallengeAnswerResult? _lastResult;

  DailyChallengeToday? get today => _today;
  bool get loading => _loading;
  String? get error => _error;
  bool get submitting => _submitting;
  String? get submitError => _submitError;
  DailyChallengeAnswerResult? get lastResult => _lastResult;

  /// Prefers the richer `me` stats (with the month's place) when loaded.
  DailyChallengeStats get stats =>
      _stats ?? _today?.stats ?? const DailyChallengeStats();

  Future<void>? _pending;

  /// [silent] refreshes in the background (push, app resume): the current
  /// content stays on screen with no spinner, and a failure keeps it as is.
  /// Calls made while a request runs wait for that same request.
  Future<void> load({bool silent = false}) {
    final pending = _pending;
    if (pending != null) return pending;
    final request = _fetch(showLoading: !silent || _today == null);
    _pending = request;
    return request.whenComplete(() => _pending = null);
  }

  Future<void> _fetch({required bool showLoading}) async {
    if (showLoading) {
      _loading = true;
      _error = null;
      notifyListeners();
    }
    try {
      final today = await _getToday();
      final stats = await _getStats();
      _today = today;
      _stats = stats;
      _error = null;
    } on Failure catch (f) {
      if (showLoading) _error = f.message;
    } catch (_) {
      if (showLoading) _error = 'Error inesperado al cargar el reto diario.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Sends the member's single attempt. Returns the result, or null on failure
  /// (the reason is left in [submitError]).
  Future<DailyChallengeAnswerResult?> answer({
    required DailyChallengeQuestion question,
    int? optionId,
    List<String>? words,
  }) async {
    if (_submitting) return null;
    _submitting = true;
    _submitError = null;
    notifyListeners();
    try {
      final result = await _submitAnswer(
        questionId: question.id,
        optionId: optionId,
        words: words,
      );
      _lastResult = result;
      if (!result.answer.isPractice) {
        _today = await _getToday();
        _stats = await _getStats();
      }
      return result;
    } on Failure catch (f) {
      _submitError = f.message;
      return null;
    } catch (_) {
      _submitError = 'No se pudo enviar tu respuesta. Intenta de nuevo.';
      return null;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }

  DailyChallengeQuestion? questionById(int? id) {
    for (final q in _today?.questions ?? const <DailyChallengeQuestion>[]) {
      if (q.id == id) return q;
    }
    return null;
  }
}
