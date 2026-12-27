import 'package:flutter/foundation.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../domain/entities/daily_challenge.dart';
import '../../../../domain/entities/daily_challenge_summary.dart';
import '../../../providers/daily_challenge_provider.dart';
import '../../games/game_feel.dart';

/// Where a question is: choosing, waiting for the verdict, the verdict on the
/// options, and the points with what comes next.
enum ChallengePlayPhase { ask, sending, reveal, done }

/// One question being played: the option picked and the steps of the answer,
/// with their sounds.
class ChallengePlayController extends ChangeNotifier {
  final DailyChallengeQuestion question;

  ChallengePlayController(this.question);

  int? selected;
  ChallengePlayPhase phase = ChallengePlayPhase.ask;
  DailyChallengeAnswerResult? result;
  bool _gone = false;

  /// The verdict is known.
  bool get revealed => phase == ChallengePlayPhase.reveal || phase == ChallengePlayPhase.done;
  bool get asking => phase == ChallengePlayPhase.ask;

  void pick(int optionId) {
    if (!asking) return;
    selected = optionId;
    GameFeel.play(GameSound.tap);
    GameFeel.tick();
    notifyListeners();
  }

  /// Sends the answer. A short suspense, the verdict, then the points. Returns
  /// why it could not be sent, or null when all went well.
  Future<String?> send(DailyChallengeProvider provider, {required bool calm}) async {
    if (!asking || selected == null) return null;
    _go(ChallengePlayPhase.sending);
    GameFeel.play(GameSound.suspense);
    final pending = provider.answer(question: question, optionId: selected);
    await _wait(1000, calm);
    final answered = await pending;
    if (_gone) return null;
    if (answered == null) {
      _go(ChallengePlayPhase.ask);
      return provider.submitError ?? '';
    }

    result = answered;
    final right = answered.answer.isCorrect;
    GameFeel.play(right ? GameSound.correct : GameSound.wrong);
    right ? GameFeel.strong() : GameFeel.light();
    _go(ChallengePlayPhase.reveal);
    await _wait(750, calm);
    if (_gone) return null;
    if (answered.answer.pointsAwarded > 0) GameFeel.play(GameSound.points);
    _go(ChallengePlayPhase.done);
    return null;
  }

  Future<void> _wait(int ms, bool calm) => Future<void>.delayed(Duration(milliseconds: calm ? 0 : ms));

  void _go(ChallengePlayPhase next) {
    phase = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _gone = true;
    super.dispose();
  }
}
