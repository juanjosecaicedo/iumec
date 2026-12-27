import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../daily_challenge/motion/challenge_motion.dart';

/// The sky behind a level being played, with clouds that drift slowly and,
/// with [hills], two green hills along the bottom.
class WsSkyScene extends StatefulWidget {
  final Widget child;
  final bool hills;

  const WsSkyScene({super.key, required this.child, this.hills = true});

  @override
  State<WsSkyScene> createState() => _WsSkySceneState();
}

class _WsSkySceneState extends State<WsSkyScene> with SingleTickerProviderStateMixin {
  late final AnimationController _drift = AnimationController(vsync: this, duration: const Duration(seconds: 28));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ChallengeMotion.reduced(context)) {
      _drift.stop();
    } else if (!_drift.isAnimating) {
      _drift.repeat();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(fit: StackFit.expand, children: [
      RepaintBoundary(
        child: CustomPaint(painter: _SkyPainter(LuminaFaithDesignSystem.wordSky(context), widget.hills, _drift)),
      ),
      widget.child,
    ]);
  }
}

class _SkyPainter extends CustomPainter {
  final WordSkyColors colors;
  final bool hills;
  final Animation<double> drift;

  _SkyPainter(this.colors, this.hills, this.drift) : super(repaint: drift);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = colors.sky);
    final sx = size.width / 390;
    final sway = math.sin(drift.value * 2 * math.pi) * 34;
    _cloud(canvas, Offset(46 * sx + sway, size.height - 230), 88);
    _cloud(canvas, Offset(300 * sx - sway, size.height - 290), 60);
    if (!hills) return;

    // Drawn on the design's 844-high screen, resting on the bottom.
    final base = size.height - 844;
    final back = Path()
      ..moveTo(0, base + 700)
      ..quadraticBezierTo(90 * sx, base + 630, 200 * sx, base + 690)
      ..quadraticBezierTo(310 * sx, base + 750, 390 * sx, base + 660);
    final front = Path()
      ..moveTo(0, base + 760)
      ..quadraticBezierTo(120 * sx, base + 700, 240 * sx, base + 752)
      ..quadraticBezierTo(330 * sx, base + 791, 390 * sx, base + 730);
    for (final (path, color) in [(back, colors.hill), (front, colors.hillDeep)]) {
      path
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }
  }

  void _cloud(Canvas canvas, Offset at, double w) {
    final paint = Paint()..color = colors.cloud;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(at.dx, at.dy, w, w * .27), Radius.circular(w * .14)), paint);
    canvas.drawCircle(at + Offset(w * .2, w * .02), w * .22, paint);
    canvas.drawCircle(at + Offset(w * .48, -w * .08), w * .29, paint);
    canvas.drawCircle(at + Offset(w * .78, w * .06), w * .2, paint);
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.colors != colors || old.hills != hills;
}
