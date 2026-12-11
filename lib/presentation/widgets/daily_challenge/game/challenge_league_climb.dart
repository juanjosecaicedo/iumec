import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../motion/challenge_burst_painter.dart';
import '../motion/challenge_confetti.dart';
import '../motion/challenge_motion.dart';
import '../motion/challenge_rays_painter.dart';
import 'challenge_league_badge.dart';

/// Last week's division and this week's, animated by the result:
/// - promoted: the new division rises and lands with a bounce, a burst,
///   confetti and slow sunbeams behind it;
/// - demoted: it slides gently down, nothing loud;
/// - stayed: it simply fades in.
class ChallengeLeagueClimb extends StatefulWidget {
  final String from;
  final String to;
  final int? fromLevel;
  final int? toLevel;
  final String result;

  const ChallengeLeagueClimb({super.key, required this.from, required this.to, this.fromLevel, this.toLevel, required this.result});

  @override
  State<ChallengeLeagueClimb> createState() => _ChallengeLeagueClimbState();
}

class _ChallengeLeagueClimbState extends State<ChallengeLeagueClimb> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3200));
  bool _started = false;

  bool get _up => widget.result == 'promoted';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (ChallengeMotion.reduced(context)) {
      _c.value = 1;
      return;
    }
    _c.forward();
    if (_up) Future<void>.delayed(const Duration(milliseconds: 1050), () => mounted ? HapticFeedback.mediumImpact() : null);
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

    return ChallengeConfetti(
      play: _up,
      delay: const Duration(milliseconds: 1050),
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final from = _at(0, 0.12, Curves.easeOut);
          final arrow = _at(0.12, 0.25, Curves.easeOutCubic);
          // Promoted: from 48 px below, overshoots and settles. Demoted: from above, softly.
          final land = _at(0.22, 0.42, _up ? Curves.elasticOut : Curves.easeOutCubic);
          final rise = _up ? 48.0 : (widget.result == 'demoted' ? -24.0 : 0.0);
          final squash = _up ? math.sin(_at(0.32, 0.4) * math.pi) * 0.08 : 0.0;

          return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Opacity(opacity: from, child: ChallengeLeagueBadge(name: widget.from, level: widget.fromLevel)),
            Opacity(
              opacity: arrow,
              child: Transform.translate(
                offset: Offset(-10 * (1 - arrow), 0),
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Icon(Icons.arrow_forward_rounded, color: cs.onSurfaceVariant)),
              ),
            ),
            CustomPaint(
              painter: _up ? ChallengeRaysPainter(turn: _c.value * math.pi / 2, opacity: _at(0.3, 0.5) * (1 - _at(0.85, 1)), color: cs.primary) : null,
              foregroundPainter: _up ? ChallengeBurstPainter(progress: _at(0.33, 0.6), color: cs.primary, sparkle: cs.onSurface, rays: 10) : null,
              child: Opacity(
                opacity: _at(0.22, 0.3).clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, rise * (1 - land)),
                  child: Transform.scale(scaleX: 1 + squash, scaleY: 1 - squash, child: ChallengeLeagueBadge(name: widget.to, level: widget.toLevel, target: true, up: _up)),
                ),
              ),
            ),
          ]);
        },
      ),
    );
  }
}
