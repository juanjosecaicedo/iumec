import 'package:flutter/foundation.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../../../../domain/entities/daily_challenge_summary.dart';
import '../../../providers/daily_challenge_provider.dart';
import '../../games/game_feel.dart';

/// Where a passage is: being filled, on its way, its words checked one by
/// one, and the points with what comes next.
enum PassagePhase { ask, sending, check, done }

/// A passage in play once it is sent: the server's verdict is told word by
/// word, with a note that goes up for each one that is right.
class PassagePlayController extends ChangeNotifier {
  final DailyChallengeQuestion question;

  PassagePlayController(this.question);

  PassagePhase phase = PassagePhase.ask;
  DailyChallengeAnswerResult? result;

  /// Words already checked.
  int checked = 0;
  bool _gone = false;

  bool get asking => phase == PassagePhase.ask;

  /// Right or wrong, or null while it has not been checked.
  bool? verdictOf(int blank) {
    final results = result?.answer.passage?.results;
    return results == null || blank >= checked || blank >= results.length ? null : results[blank];
  }

  String? expectedAt(int blank) => result?.answer.passage?.expected.elementAtOrNull(blank);

  /// Share of the words found right so far: how high the sun is.
  double get climb {
    final passage = result?.answer.passage;
    if (passage == null || passage.totalBlanks == 0) return 0;
    return passage.results.take(checked).where((ok) => ok).length / passage.totalBlanks;
  }

  /// Sends the words and tells the verdict. Returns why they could not be
  /// sent, or null when all went well.
  Future<String?> send(DailyChallengeProvider provider, List<String> words, {required bool calm}) async {
    if (!asking) return null;
    _go(PassagePhase.sending);
    final pending = provider.answer(question: question, words: words);
    await _wait(500, calm);
    final answered = await pending;
    if (_gone) return null;
    if (answered == null) {
      _go(PassagePhase.ask);
      return provider.submitError ?? '';
    }

    result = answered;
    phase = PassagePhase.check;
    final results = answered.answer.passage?.results ?? const <bool>[];
    var right = 0;
    for (final ok in results) {
      ok ? GameFeel.solo(GameSound.letter, step: 2 * right++) : GameFeel.solo(GameSound.miss);
      ok ? GameFeel.light() : GameFeel.tick();
      checked++;
      notifyListeners();
      await _wait(480, calm);
      if (_gone) return null;
    }
    await _wait(200, calm);
    if (_gone) return null;
    GameFeel.solo(answered.answer.isCorrect ? GameSound.correct : GameSound.points);
    _go(PassagePhase.done);
    return null;
  }

  Future<void> _wait(int ms, bool calm) => Future<void>.delayed(Duration(milliseconds: calm ? 0 : ms));

  void _go(PassagePhase next) {
    phase = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _gone = true;
    super.dispose();
  }
}
