import 'dart:math';
import 'package:flutter/animation.dart';

/// Times of the rolling counter, in milliseconds.
abstract final class RollingMotion {
  static const curve = Cubic(0.22, 1, 0.36, 1);
  static const width = 200;
  static const pulse = Duration(milliseconds: 300);
  static const _step = 420, _extraStep = 45, _longest = 750, _stagger = 45;

  /// How long a digit takes to go through [steps] numbers.
  static int roll(int steps) => min(_step + (steps - 1) * _extraStep, _longest);

  /// The units go first; each place to the left starts a little later.
  static int delay(int place) => place * _stagger;
}

/// One digit on its way: the numbers it goes through, from the old to the new
/// one. An empty text is a place the number did not have, or no longer has.
class RollingColumn {
  final List<String> path;
  final int place;

  const RollingColumn(this.path, this.place);

  int get steps => path.length - 1;
  int get end => steps == 0 ? 0 : RollingMotion.delay(place) + RollingMotion.roll(steps);

  static List<RollingColumn> between(String from, String to, {required bool up}) {
    final length = max(from.length, to.length);
    String digit(String text, int i) {
      final at = i - (length - text.length);
      return at < 0 ? '' : text[at];
    }

    return [
      for (var i = 0; i < length; i++)
        RollingColumn(_path(digit(from, i), digit(to, i), up), length - 1 - i),
    ];
  }

  static List<String> _path(String from, String to, bool up) {
    if (from == to) return [from];
    if (from.isEmpty || to.isEmpty) return [from, to];
    final path = [from];
    for (var n = int.parse(from); '$n' != to;) {
      n = (n + (up ? 1 : 9)) % 10;
      path.add('$n');
    }
    return path;
  }
}
