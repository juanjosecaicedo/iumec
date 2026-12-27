import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../daily_challenge/motion/challenge_motion.dart';

/// A team's flag, waving; [flip] makes it face the other way.
class GameFlag extends StatefulWidget {
  final Color color;
  final double size;
  final bool flip;

  const GameFlag({super.key, required this.color, this.size = 60, this.flip = false});

  @override
  State<GameFlag> createState() => _GameFlagState();
}

class _GameFlagState extends State<GameFlag> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ChallengeMotion.reduced(context)) {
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
  Widget build(BuildContext context) => ExcludeSemantics(
        child: RepaintBoundary(
          child: Transform.flip(
            flipX: widget.flip,
            child: CustomPaint(size: Size(widget.size, widget.size * 70 / 60), painter: _FlagPainter(widget.color, _c)),
          ),
        ),
      );
}

class _FlagPainter extends CustomPainter {
  final Color color;
  final Animation<double> wave;

  _FlagPainter(this.color, this.wave) : super(repaint: wave);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 60);
    final lift = math.sin(wave.value * 2 * math.pi) * 3;
    canvas.drawPath(
      Path()
        ..moveTo(10, 8)
        ..lineTo(54, 8 + lift)
        ..lineTo(44, 23 + lift * .7)
        ..lineTo(54, 38 + lift)
        ..lineTo(10, 38)
        ..close(),
      Paint()..color = color,
    );
    canvas.drawLine(
      const Offset(8, 4),
      const Offset(8, 67),
      Paint()
        ..color = GamePalette.goldPale
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_FlagPainter old) => old.color != color;
}
