import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';

/// Gold cup of the first place, painted (icons only used here came out empty
/// on devices).
class ChallengeTrophy extends StatelessWidget {
  final double size;

  const ChallengeTrophy({super.key, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.tr('Primer lugar'),
      child: SizedBox.square(dimension: size, child: const CustomPaint(painter: _TrophyPainter())),
    );
  }
}

class _TrophyPainter extends CustomPainter {
  const _TrophyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final cup = Path()
      ..moveTo(7, 4)
      ..lineTo(17, 4)
      ..lineTo(17, 8)
      ..arcToPoint(const Offset(7, 8), radius: const Radius.circular(5))
      ..close();
    final base = Path()
      ..moveTo(10, 17)
      ..lineTo(14, 17)
      ..lineTo(15, 20)
      ..lineTo(9, 20)
      ..close();
    final handles = Path()
      ..moveTo(7, 6)
      ..lineTo(4, 6)
      ..lineTo(4, 7)
      ..arcToPoint(const Offset(7, 10), radius: const Radius.circular(3), clockwise: false)
      ..moveTo(17, 6)
      ..lineTo(20, 6)
      ..lineTo(20, 7)
      ..arcToPoint(const Offset(17, 10), radius: const Radius.circular(3))
      ..moveTo(12, 13)
      ..lineTo(12, 17);

    final fill = Paint()..color = LuminaFaithDesignSystem.trophyGold;
    final ink = Paint()
      ..color = LuminaFaithDesignSystem.trophyGoldInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(cup, fill)
      ..drawPath(base, fill)
      ..drawPath(cup, ink)
      ..drawPath(base, ink)
      ..drawPath(handles, ink);
  }

  @override
  bool shouldRepaint(_TrophyPainter old) => false;
}
