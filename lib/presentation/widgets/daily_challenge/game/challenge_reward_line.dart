import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../motion/challenge_burst_painter.dart';
import '../motion/challenge_motion.dart';
import 'challenge_glyph.dart';

/// One reward (a mission done, the chest, a bonus), animated in turn: the row
/// slides in, the icon lands like a stamp with a small burst and a tick, and
/// the points rise into place.
class ChallengeRewardLine extends StatefulWidget {
  final ChallengeGlyphKind glyph;
  final String text;
  final String? value;
  final Duration delay;

  const ChallengeRewardLine({super.key, required this.glyph, required this.text, this.value, this.delay = Duration.zero});

  @override
  State<ChallengeRewardLine> createState() => _ChallengeRewardLineState();
}

class _ChallengeRewardLineState extends State<ChallengeRewardLine> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (ChallengeMotion.reduced(context)) {
      _c.value = 1;
      return;
    }
    // The tick lands with the stamp, 380 ms after it starts.
    Future<void>.delayed(widget.delay, () => mounted ? _c.forward() : null);
    Future<void>.delayed(widget.delay + const Duration(milliseconds: 380), () => mounted ? HapticFeedback.selectionClick() : null);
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

    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final row = _at(0, 0.3, Curves.easeOutCubic);
        // The stamp comes down big and settles with a small overshoot.
        final stamp = _at(0.15, 0.45, Curves.easeOutBack);
        final value = _at(0.4, 0.75, Curves.easeOutCubic);

        return Opacity(
          opacity: row,
          child: Transform.translate(
            offset: Offset(24 * (1 - row), 0),
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(children: [
                CustomPaint(
                  painter: ChallengeBurstPainter(progress: _at(0.4, 1), color: cs.primary, sparkle: cs.onSurface, rays: 6),
                  child: Transform.scale(
                    scale: 1.8 - 0.8 * stamp,
                    child: Opacity(
                      opacity: stamp.clamp(0.0, 1.0),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: cs.primaryContainer),
                        alignment: Alignment.center,
                        child: ChallengeGlyph(widget.glyph, size: 18, color: cs.primary),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(widget.text, style: const TextStyle(fontSize: 14))),
                if (widget.value != null)
                  Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, 14 * (1 - value)),
                      child: Text(widget.value!, style: TextStyle(fontWeight: FontWeight.w800, color: cs.primary)),
                    ),
                  ),
              ]),
            ),
          ),
        );
      },
    );
  }
}
