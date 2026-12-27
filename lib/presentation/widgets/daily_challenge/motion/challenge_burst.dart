import 'package:material_ui/material_ui.dart';
import 'challenge_burst_painter.dart';
import 'challenge_motion.dart';

/// One burst of rays and sparkles around [child], after [delay]. Nothing when
/// [play] is false or the system asks for reduced motion.
class ChallengeBurst extends StatefulWidget {
  final Widget child;
  final bool play;
  final Duration delay;
  final int rays;

  /// Of the ring and the rays; the active green when null.
  final Color? color;

  const ChallengeBurst({
    super.key,
    required this.child,
    this.play = true,
    this.delay = const Duration(milliseconds: 300),
    this.rays = 10,
    this.color,
  });

  @override
  State<ChallengeBurst> createState() => _ChallengeBurstState();
}

class _ChallengeBurstState extends State<ChallengeBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || !widget.play || ChallengeMotion.reduced(context)) return;
    _started = true;
    Future<void>.delayed(widget.delay, () => mounted ? _c.forward() : null);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) => CustomPaint(
        painter: ChallengeBurstPainter(progress: _c.value, color: widget.color ?? cs.primary, sparkle: cs.onSurface, rays: widget.rays),
        child: child,
      ),
      child: widget.child,
    );
  }
}
