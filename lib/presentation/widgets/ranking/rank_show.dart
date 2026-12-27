import 'package:material_ui/material_ui.dart';
import '../../../core/game_audio/game_sound.dart';
import '../daily_challenge/motion/challenge_motion.dart';
import '../games/game_feel.dart';
import 'rank_models.dart';

/// The show of a ranking, in milliseconds: the podium comes up, then the
/// member's row wins its points and passes the others one by one. Sounds
/// never overlap, and going down is slower and silent.
class RankShow extends ChangeNotifier {
  RankShow(TickerProvider vsync) : clock = AnimationController(vsync: vsync, upperBound: _longest) {
    clock.addListener(_cue);
  }

  static const double _longest = 8000;
  static const double _gainAt = 1700;
  static const _step = Cubic(.3, 1.2, .4, 1);

  final AnimationController clock;
  RankMove? move;
  double _heard = 0;
  bool _loud = false;

  double get _pace => move?.fell ?? false ? 1.4 : 1;
  double _stepAt(int k) => _gainAt + (650 + 600 * k) * _pace;
  double get doneAt => _stepAt(move?.steps ?? 0) + 50;

  bool get done => clock.value >= doneAt;
  bool get lifted => move != null && clock.value >= _gainAt && !done;

  /// From 0 to 1, the points won being added.
  double get gained => move == null ? 1 : ((clock.value - _gainAt) / 500).clamp(0.0, 1.0);
  double walked(int k) => _step.transform(((clock.value - _stepAt(k)) / (550 * _pace)).clamp(0.0, 1.0));

  /// Starts at [from]; [loud] when the member asked for it by touching a tab.
  void play(BuildContext context, RankMove? next, {double from = 0, required bool loud}) {
    move = next;
    _heard = from;
    _loud = (loud || (next?.rose ?? false)) && !(next?.fell ?? false);
    if (ChallengeMotion.reduced(context)) {
      _loud = false;
      clock.value = _longest;
      return;
    }
    final end = doneAt + 700;
    clock.value = from;
    clock.animateTo(end, duration: Duration(milliseconds: (end - from).round()));
  }

  void _cue() {
    final now = clock.value, before = _heard;
    _heard = now;
    bool passed(double at) => before < at && now >= at;
    if (!_loud) return;
    if (passed(1000)) GameFeel.solo(GameSound.star, step: 1);
    final m = move;
    if (m == null) return;
    for (var k = 0; k < m.steps; k++) {
      if (!passed(_stepAt(k))) continue;
      GameFeel.solo(GameSound.letter, step: 4 + 3 * k);
      GameFeel.tick();
    }
    if (passed(doneAt)) {
      GameFeel.solo(GameSound.correct);
      GameFeel.light();
    }
  }

  @override
  void dispose() {
    GameFeel.hush();
    clock.dispose();
    super.dispose();
  }
}
