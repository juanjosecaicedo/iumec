import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../motion/challenge_motion.dart';

/// The sun of the daily challenge, with rays that turn very slowly.
class ChallengeSun extends StatefulWidget {
  final double size;

  /// A small sun in a list: its rays do not turn.
  final bool still;

  const ChallengeSun({super.key, required this.size, this.still = false});

  @override
  State<ChallengeSun> createState() => _ChallengeSunState();
}

class _ChallengeSunState extends State<ChallengeSun> with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(vsync: this, duration: const Duration(seconds: 40));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.still || ChallengeMotion.reduced(context)) {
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
  Widget build(BuildContext context) {
    final dawn = LuminaFaithDesignSystem.dawn(context);
    return RepaintBoundary(
      child: CustomPaint(size: Size.square(widget.size), painter: _SunPainter(dawn.sun, dawn.ray, _turn)),
    );
  }
}

class _SunPainter extends CustomPainter {
  final Color sun;
  final Color ray;
  final Animation<double> turn;

  _SunPainter(this.sun, this.ray, this.turn) : super(repaint: turn);

  static const _rays = 12;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide / 200);
    final beam = Path()
      ..moveTo(-9, -66)
      ..lineTo(0, -98)
      ..lineTo(9, -66)
      ..close();
    final paint = Paint()..color = ray;
    canvas.save();
    canvas.rotate(turn.value * 2 * math.pi);
    for (var i = 0; i < _rays; i++) {
      canvas.drawPath(beam, paint);
      canvas.rotate(2 * math.pi / _rays);
    }
    canvas.restore();
    canvas.drawCircle(Offset.zero, 58, Paint()..color = sun);
  }

  @override
  bool shouldRepaint(_SunPainter old) => old.sun != sun || old.ray != ray;
}
