import 'package:material_ui/material_ui.dart';
import '../../games/art/game_svg.dart';

/// The hill the divisions climb over, stretched to the stage.
class LeagueHill extends StatelessWidget {
  final Color color;

  const LeagueHill({super.key, required this.color});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: CustomPaint(painter: _HillPainter(color)));
}

class _HillPainter extends CustomPainter {
  final Color color;

  const _HillPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 390, size.height / 330);
    canvas.drawPath(gamePath('M0 262 C73 245 145 224 215 200 C285 176 343 157 390 142 L390 330 L0 330 Z'), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_HillPainter old) => old.color != color;
}
