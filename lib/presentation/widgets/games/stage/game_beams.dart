import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../daily_challenge/motion/challenge_motion.dart';
import '../art/game_svg.dart';

/// Two beams of light that sway over a stage.
class GameBeams extends StatefulWidget {
  const GameBeams({super.key});

  @override
  State<GameBeams> createState() => _GameBeamsState();
}

class _GameBeamsState extends State<GameBeams> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 5), value: .5);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ChallengeMotion.reduced(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: RepaintBoundary(child: CustomPaint(painter: _BeamsPainter(_c))));
}

class _BeamsPainter extends CustomPainter {
  final Animation<double> sway;

  _BeamsPainter(this.sway) : super(repaint: sway);

  /// Each beam and the point it hangs from, on a 390 × 300 grid.
  static const _beams = [('M60 -10 L-60 300 L110 300 Z', Offset(25, -10)), ('M330 -10 L280 300 L450 300 Z', Offset(365, -10))];

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.max(size.width / 390, size.height / 300);
    canvas.translate((size.width - 390 * scale) / 2, (size.height - 300 * scale) / 2);
    canvas.scale(scale);
    final paint = Paint()..color = Colors.white.withValues(alpha: .07);
    final turn = (Curves.easeInOut.transform(sway.value) - .5) * 10 * math.pi / 180;
    for (final (d, top) in _beams) {
      canvas.save();
      canvas.translate(top.dx, top.dy);
      canvas.rotate(turn);
      canvas.translate(-top.dx, -top.dy);
      canvas.drawPath(gamePath(d), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BeamsPainter old) => old.sway != sway;
}
