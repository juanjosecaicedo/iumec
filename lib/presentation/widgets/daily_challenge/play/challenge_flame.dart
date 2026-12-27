import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../motion/challenge_motion.dart';
import 'challenge_flame_painter.dart';

/// The streak's flame, in color and flickering. Still when [lit] is false or
/// with reduced motion.
class ChallengeFlame extends StatefulWidget {
  final double size;
  final bool lit;

  const ChallengeFlame({super.key, required this.size, this.lit = true});

  @override
  State<ChallengeFlame> createState() => _ChallengeFlameState();
}

class _ChallengeFlameState extends State<ChallengeFlame> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _flicker();
  }

  @override
  void didUpdateWidget(ChallengeFlame old) {
    super.didUpdateWidget(old);
    _flicker();
  }

  void _flicker() {
    if (!widget.lit || ChallengeMotion.reduced(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final off = Theme.of(context).colorScheme.outline;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(widget.size * 48 / 56, widget.size),
        painter: ChallengeFlamePainter(
          _c,
          widget.lit ? LuminaFaithDesignSystem.flameOuter : off,
          widget.lit ? LuminaFaithDesignSystem.flameInner : Theme.of(context).colorScheme.surface,
        ),
      ),
    );
  }
}
