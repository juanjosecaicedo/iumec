import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../games/art/campfire_art.dart';
import '../../games/art/game_svg.dart';
import '../motion/challenge_motion.dart';

/// The night over the streak: stars that twinkle and the ground with the logs
/// of the campfire, at the bottom.
class StreakSky extends StatefulWidget {
  const StreakSky({super.key});

  @override
  State<StreakSky> createState() => _StreakSkyState();
}

class _StreakSkyState extends State<StreakSky> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));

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
  Widget build(BuildContext context) => ExcludeSemantics(child: RepaintBoundary(child: CustomPaint(painter: _SkyPainter(_c))));
}

class _SkyPainter extends CustomPainter {
  final Animation<double> clock;

  _SkyPainter(this.clock) : super(repaint: clock);

  /// Where each star is on the 390 grid, its radius and its delay in seconds.
  static const _stars = [
    (40.0, 80.0, 1.6, 0.0),
    (86.0, 150.0, 1.2, .7),
    (330.0, 74.0, 1.8, 1.3),
    (300.0, 170.0, 1.2, .4),
    (356.0, 214.0, 1.5, 1.9),
    (28.0, 236.0, 1.3, 1.1),
    (120.0, 66.0, 1.2, 2.1),
    (262.0, 62.0, 1.3, .9),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final (x, y, r, delay) in _stars) {
      final wave = (1 - math.cos((clock.value + delay / 2.6) * 2 * math.pi)) / 2;
      canvas.drawCircle(
        Offset(size.width * x / 390, size.height * y / 390),
        r,
        Paint()..color = Colors.white.withValues(alpha: .35 + .65 * wave),
      );
    }
    // The logs keep their shape; only the ground reaches both sides.
    final base = size.height - campfireGrid.height;
    canvas.save();
    canvas.translate(0, base);
    canvas.scale(size.width / campfireGrid.width, 1);
    paintGameShapes(canvas, [campfire.first]);
    canvas.restore();
    canvas.translate((size.width - campfireGrid.width) / 2, base);
    paintGameShapes(canvas, [campfire.last]);
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.clock != clock;
}
