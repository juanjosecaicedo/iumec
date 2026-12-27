import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../core/game_audio/game_sound.dart';
import '../../../design_system.dart';
import '../daily_challenge/motion/challenge_burst.dart';
import '../daily_challenge/motion/challenge_motion.dart';
import '../games/game_feel.dart';

/// One star of the result. An earned star spins in with a spring, gives a
/// light tap and a burst of rays; a missing one fades in as an outline.
/// [delay] staggers the three stars. Static when reduced motion is on.
class WsStarPop extends StatefulWidget {
  final bool earned;
  final double size;
  final Duration delay;

  /// Its place among the three: each star sounds a note higher.
  final int index;

  const WsStarPop({super.key, required this.earned, required this.size, required this.delay, this.index = 0});

  @override
  State<WsStarPop> createState() => _WsStarPopState();
}

class _WsStarPopState extends State<WsStarPop> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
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
    Future<void>.delayed(widget.delay, () {
      if (!mounted) return;
      if (widget.earned) {
        GameFeel.play(GameSound.star, step: widget.index);
        GameFeel.light();
      }
      _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final star = Icon(
      widget.earned ? Icons.star_rounded : Icons.star_border_rounded,
      size: widget.size,
      color: widget.earned ? LuminaFaithDesignSystem.starYellow : cs.outline,
    );

    return ChallengeBurst(
      play: widget.earned,
      delay: widget.delay + const Duration(milliseconds: 180),
      rays: 8,
      color: LuminaFaithDesignSystem.starYellow,
      child: AnimatedBuilder(
        animation: _c,
        child: star,
        builder: (context, child) {
          final t = _c.value;
          if (!widget.earned) return Opacity(opacity: ChallengeMotion.phase(t, 0, 0.6), child: child);
          final scale = ChallengeMotion.phase(t, 0, 1, Curves.elasticOut);
          final turn = (1 - ChallengeMotion.phase(t, 0, 0.6, Curves.easeOutCubic)) * -math.pi / 3;
          return Opacity(
            opacity: ChallengeMotion.phase(t, 0, 0.2),
            child: Transform.rotate(angle: turn, child: Transform.scale(scale: scale, child: child)),
          );
        },
      ),
    );
  }
}
