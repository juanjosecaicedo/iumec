import 'package:material_ui/material_ui.dart';

/// Timings of the story reactions (see the "Reacciones" design board).
class ReactionTrayMotion {
  ReactionTrayMotion._();

  static const entry = Duration(milliseconds: 550);
  static const stagger = Duration(milliseconds: 60);
  static const hover = Duration(milliseconds: 220);
  static const pop = Duration(milliseconds: 550);
  static const burst = Duration(milliseconds: 1600);

  /// 1 → 1.7 → 0.9 → 1.12 → 1 when a reaction is picked.
  static final popScale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1, end: 1.7), weight: 35),
    TweenSequenceItem(tween: Tween(begin: 1.7, end: 0.9), weight: 25),
    TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.12), weight: 20),
    TweenSequenceItem(tween: Tween(begin: 1.12, end: 1), weight: 20),
  ]);
}
