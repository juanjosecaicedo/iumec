import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../daily_challenge/motion/challenge_motion.dart';
import '../../games/game_feel.dart';
import 'ws_map_frame.dart';

/// The show of the map after a level, in milliseconds: the stars land, the
/// trail fills, the padlock of the next world breaks if there is one, and
/// the pin walks to the next level. One sound at a time.
class WsMapJourney {
  WsMapJourney(TickerProvider vsync) : clock = AnimationController(vsync: vsync, upperBound: _longest) {
    clock.addListener(_cue);
  }

  static const double _longest = 20000;
  static const double _starEvery = 330;

  final AnimationController clock;
  WsMapTrip? trip;
  double _heard = 0;

  double get _now => clock.value;
  double get _trailAt => (trip?.stars.isEmpty ?? true) ? 300 : 300 + _starEvery * trip!.stars.length + 210;
  double get _shakeAt => _trailAt + 950;
  double get _breakAt => _trailAt + 1300;
  double get _walkAt => trip?.breaks ?? false ? _trailAt + 2000 : _trailAt;
  double get _end => trip == null ? 0 : (trip!.walks ? _walkAt + 1050 : _trailAt);

  bool get running => trip != null && _now < _end;
  bool get arrived => trip != null && !running;

  /// Stars of [level] already in place.
  int starsOf(int level, int won) {
    final t = trip;
    if (t == null) return won;
    final waiting = t.stars.indexed.where((s) => s.$2.$1 == level && _now < 300 + _starEvery * s.$1).length;
    return won - waiting;
  }

  int get starsWaiting => trip == null ? 0 : trip!.stars.indexed.where((s) => _now < 300 + _starEvery * s.$1).length;

  /// Levels finished in this trip whose stars are still to land.
  int get levelsWaiting => trip != null && _now < 300 ? trip!.finished : 0;

  double _phase(double from, double ms) => ((_now - from) / ms).clamp(0.0, 1.0);

  /// How much of the new stretch is green, and how much the pin has walked.
  double get trail => trip == null ? 1 : _phase(_trailAt, 850);
  double get walk => trip == null ? 1 : Curves.easeInOut.transform(_phase(_walkAt, 1000));
  bool get walking => running && trip!.walks && _now >= _walkAt;
  bool get shaking => (trip?.breaks ?? false) && _now >= _shakeAt && _now < _breakAt;
  bool get broken => trip == null || !trip!.breaks || _now >= _breakAt;
  bool get breaking => (trip?.breaks ?? false) && _now >= _breakAt && _now < _breakAt + 1600;

  /// Leaves the map as it was for [next]; [start] sets it going.
  void prepare(WsMapTrip? next) {
    trip = next;
    _heard = 0;
    clock.value = 0;
  }

  void start(BuildContext context) {
    if (trip == null || clock.isAnimating || clock.value > 0) return;
    if (ChallengeMotion.reduced(context)) {
      _heard = _longest;
      clock.value = _longest;
      return;
    }
    final until = _end + 1200;
    clock.animateTo(until, duration: Duration(milliseconds: until.round()));
  }

  void _cue() {
    final before = _heard, now = _now;
    if (now < before) return;
    _heard = now;
    final t = trip;
    if (t == null) return;
    void at(double when, GameSound sound, [int step = 0, bool strong = false]) {
      if (before >= when || now < when) return;
      GameFeel.solo(sound, step: step);
      strong ? GameFeel.strong() : GameFeel.tick();
    }

    for (var i = 0; i < t.stars.length; i++) {
      at(300 + _starEvery * i, GameSound.star, t.stars[i].$2);
    }
    if (!t.walks) return;
    for (var i = 0; i < 7; i++) {
      at(_trailAt + 110 * i, GameSound.letter, i);
    }
    if (t.breaks) at(_shakeAt, GameSound.lock, 0, true);
    at(_end, t.breaks ? GameSound.victory : GameSound.correct, 0, true);
  }

  void dispose() {
    GameFeel.hush();
    clock.dispose();
  }
}
