import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../games/art/game_svg.dart';
import '../motion/challenge_motion.dart';

/// Twelve wide beams that turn very slowly behind what is celebrated.
class CelebrationRays extends StatefulWidget {
  const CelebrationRays({super.key});

  @override
  State<CelebrationRays> createState() => _CelebrationRaysState();
}

class _CelebrationRaysState extends State<CelebrationRays> with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(vsync: this, duration: const Duration(seconds: 40));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ChallengeMotion.reduced(context)) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: RepaintBoundary(child: CustomPaint(size: const Size.square(620), painter: _RaysPainter(_turn))));
}

class _RaysPainter extends CustomPainter {
  final Animation<double> turn;

  _RaysPainter(this.turn) : super(repaint: turn);

  @override
  void paint(Canvas canvas, Size size) {
    final beam = Paint()..color = Colors.white.withValues(alpha: .09);
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide / 200);
    canvas.rotate(turn.value * 2 * math.pi);
    for (var i = 0; i < 12; i++) {
      canvas.drawPath(gamePath('M-9 0 L-15 -100 L15 -100 L9 0 Z'), beam);
      canvas.rotate(math.pi / 6);
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => old.turn != turn;
}
