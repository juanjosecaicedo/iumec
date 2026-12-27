import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../daily_challenge/motion/challenge_motion.dart';

/// The grid's movements: the letters of a word just found jump one after
/// another, the whole grid ripples when the level is done, a wrong word
/// shakes and a hint pulses.
class WsGridMotion {
  final AnimationController _hop;
  final AnimationController _wave;
  final AnimationController _shake;
  final AnimationController _hint;

  WsGridMotion(TickerProvider vsync)
      : _hop = AnimationController(vsync: vsync, duration: const Duration(milliseconds: 1200)),
        _wave = AnimationController(vsync: vsync, duration: const Duration(milliseconds: 1200)),
        _shake = AnimationController(vsync: vsync, duration: const Duration(milliseconds: 380)),
        _hint = AnimationController(vsync: vsync, duration: const Duration(milliseconds: 3000));

  /// What makes the letters paint again; the shake only moves the grid.
  late final Listenable repaint = Listenable.merge([_hop, _wave, _hint]);
  Animation<double> get shaking => _shake;

  void playHop() => _hop.forward(from: 0);
  void playWave() => _wave.forward(from: 0);
  void playShake() => _shake.forward(from: 0);
  void playHint() => _hint.forward(from: 0);

  /// How high (0 → 1 → 0) letter [index] of the last word is; -1 is no letter.
  double hop(int index) {
    if (index < 0) return 0;
    final start = math.min(index * .042, .55);
    return math.sin(ChallengeMotion.phase(_hop.value, start, start + .42) * math.pi);
  }

  /// The same for the ripple, from the top-left corner to the opposite one.
  double wave(int row, int col, int size) {
    final start = (row + col) / math.max(1, size * 2 - 2) * .54;
    return math.sin(ChallengeMotion.phase(_wave.value, start, start + .46) * math.pi);
  }

  double get dx => math.sin(_shake.value * math.pi * 5) * 7 * (1 - _shake.value);

  double get hintScale => 1 + math.sin(_hint.value * math.pi * 6).abs() * .16;

  void dispose() {
    for (final c in [_hop, _wave, _shake, _hint]) {
      c.dispose();
    }
  }
}
