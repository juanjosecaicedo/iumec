import 'package:material_ui/material_ui.dart';
import 'challenge_confetti_painter.dart';
import 'challenge_motion.dart';

/// A single, short confetti burst over [child] when [play] is true. Colours
/// come from the theme; nothing is drawn when reduced motion is on.
class ChallengeConfetti extends StatefulWidget {
  final Widget child;
  final bool play;

  /// Lets the icon underneath land first.
  final Duration delay;

  /// Other colors than the theme's, for the games in play.
  final List<Color>? colors;

  const ChallengeConfetti({super.key, required this.child, this.play = true, this.delay = const Duration(milliseconds: 180), this.colors});

  @override
  State<ChallengeConfetti> createState() => _ChallengeConfettiState();
}

class _ChallengeConfettiState extends State<ChallengeConfetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  List<ConfettiPiece> _pieces = const [];
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || !widget.play || ChallengeMotion.reduced(context)) return;
    _started = true;
    final cs = Theme.of(context).colorScheme;
    _pieces = ConfettiPiece.burst(widget.colors ?? [cs.primary, cs.primaryContainer, cs.onSurface, cs.outline]);
    Future<void>.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (_, __) => CustomPaint(
                  painter: ChallengeConfettiPainter(_pieces, _controller.value),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
