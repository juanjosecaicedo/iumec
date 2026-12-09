import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/daily_challenge.dart';
import '../../domain/entities/daily_challenge_competition.dart';
import '../../domain/usecases/daily_challenge_competition_usecases.dart';
import 'loadable.dart';
import 'safe_notifier_mixin.dart';

/// One competition the member follows: its detail, the application, the
/// votes and, for a representative, today's round.
@lazySingleton
class DailyChallengeCompetitionProvider extends ChangeNotifier with SafeNotifierMixin {
  final GetChallengeCompetitionUseCase _get;
  final ApplyToChallengeCompetitionUseCase _apply;
  final VoteInChallengeCompetitionUseCase _vote;
  final ChallengeCompetitionRoundUseCase _round;

  DailyChallengeCompetitionProvider(this._get, this._apply, this._vote, this._round);

  final Loadable<ChallengeCompetitionDetail> detail = Loadable();
  final Loadable<CompetitionRound> round = Loadable();
  int? _id;
  bool busy = false;
  String? actionError;

  /// Loads [id]; another competition first clears what was on screen.
  Future<void> load(int id, {bool silent = false}) {
    if (_id != id) {
      _id = id;
      detail.value = null;
      round.value = null;
    }
    return detail.run(() => _get(id), fallbackError: 'No pudimos cargar la competencia.', notify: notifyListeners, silent: silent);
  }

  Future<void> loadRound() {
    final id = _id;
    if (id == null) return Future.value();
    return round.run(() => _round(id), fallbackError: 'No pudimos cargar la ronda.', notify: notifyListeners);
  }

  Future<bool> apply({String? pitch, int? unitId}) =>
      _act(() async => detail.value = await _apply(_id!, pitch: pitch, unitId: unitId));

  Future<bool> withdraw() => _act(() async => detail.value = await _apply.withdraw(_id!));

  Future<bool> toggleVote(CompetitionCandidate candidate) {
    final voted = detail.value?.vote?.votedCandidateIds.contains(candidate.id) ?? false;
    return _act(() async => detail.value = await _vote(_id!, candidate.id, add: !voted));
  }

  /// Sends the answer and returns the question with its revealed answer.
  Future<DailyChallengeQuestion?> answer(DailyChallengeQuestion question, {int? optionIndex, List<String>? words}) async {
    DailyChallengeQuestion? answered;
    await _act(() async {
      round.value = await _round.answer(_id!, question.id, optionIndex: optionIndex, words: words);
      answered = round.value!.questions.where((q) => q.id == question.id).firstOrNull;
    });
    return answered;
  }

  Future<bool> _act(Future<void> Function() run) async {
    if (busy || _id == null) return false;
    busy = true;
    actionError = null;
    notifyListeners();
    try {
      await run();
      return true;
    } on Failure catch (f) {
      actionError = f.message;
      return false;
    } catch (_) {
      actionError = 'No pudimos completar la acción. Inténtalo de nuevo.';
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
