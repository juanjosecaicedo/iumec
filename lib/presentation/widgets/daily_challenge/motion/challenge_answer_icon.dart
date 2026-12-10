import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'challenge_burst_painter.dart';
import 'challenge_mark_painter.dart';
import 'challenge_motion.dart';

/// The answer's verdict, animated in three beats:
/// - right: the circle springs in, the check draws itself, then a burst of rays
///   and a little bounce;
/// - wrong: the circle drops in, the cross draws itself and the icon shakes
///   "no", without a burst.
class ChallengeAnswerIcon extends StatefulWidget {
  final bool correct;
  final double size;

  const ChallengeAnswerIcon({super.key, required this.correct, this.size = 72});

  @override
  State<ChallengeAnswerIcon> createState() => _ChallengeAnswerIconState();
}

class _ChallengeAnswerIconState extends State<ChallengeAnswerIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (ChallengeMotion.reduced(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _at(double begin, double end, [Curve curve = Curves.linear]) => ChallengeMotion.phase(_c.value, begin, end, curve);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ok = widget.correct;

    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final enter = _at(0, 0.3, ok ? Curves.elasticOut : Curves.easeOutBack);
        final mark = _at(0.18, 0.45, Curves.easeOutCubic);
        // Right: a bounce when the burst lands. Wrong: a damped "no" shake.
        final bounce = ok ? math.sin(_at(0.45, 0.65) * math.pi) * 0.12 : 0.0;
        final shake = ok ? 0.0 : math.sin(_at(0.45, 0.85) * math.pi * 6) * 7 * (1 - _at(0.45, 0.85));

        return Transform.translate(
          offset: Offset(shake, 0),
          child: Transform.scale(
            scale: (0.3 + 0.7 * enter) + bounce,
            child: CustomPaint(
              painter: ok
                  ? ChallengeBurstPainter(progress: _at(0.4, 1), color: cs.primary, sparkle: cs.onSurface)
                  : null,
              child: Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(shape: BoxShape.circle, color: ok ? cs.primaryContainer : cs.errorContainer),
                child: CustomPaint(
                  painter: ChallengeMarkPainter(check: ok, progress: mark, color: ok ? cs.primary : cs.onErrorContainer),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
