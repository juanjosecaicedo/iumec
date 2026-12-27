import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../games/art/badge_paths.dart';
import '../../games/art/game_svg.dart';
import 'badge_look.dart';

/// A badge as a rosette with two ribbons; grey until it is won.
class BadgeMedal extends StatelessWidget {
  final String? badge;
  final double width;
  final bool earned;

  const BadgeMedal({super.key, required this.badge, required this.width, this.earned = true});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(size: Size(width, width * 1.12), painter: _MedalPainter(BadgeLook.of(badge), earned)),
      );
}

class _MedalPainter extends CustomPainter {
  final BadgeLook look;
  final bool earned;

  const _MedalPainter(this.look, this.earned);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    final cloth = Paint()..color = earned ? look.color : GamePalette.badgeOff;
    canvas.drawPath(gamePath(badgeRibbons), cloth);
    canvas.drawPath(gamePath(badgeRosette), cloth);
    canvas.drawCircle(const Offset(50, 49.5), 33, Paint()..color = earned ? Colors.white : GamePalette.badgeOffSoft);
    canvas.translate(26, 25.5);
    canvas.scale(2);
    canvas.drawPath(
      gamePath(look.glyph.d),
      Paint()
        ..color = earned ? look.color : GamePalette.badgeOffInk
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_MedalPainter old) => old.look != look || old.earned != earned;
}
