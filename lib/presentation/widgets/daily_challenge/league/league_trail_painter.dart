import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';

/// The trail between the divisions: gold as far as the member walked, dots
/// from there on.
class LeagueTrailPainter extends CustomPainter {
  final List<Offset> points;
  final int current;

  const LeagueTrailPainter(this.points, this.current);

  @override
  void paint(Canvas canvas, Size size) {
    final dot = Paint()..color = Colors.white.withValues(alpha: .35);
    final gold = Paint()
      ..color = GamePalette.goldLight
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i + 1 < points.length; i++) {
      final a = points[i], b = points[i + 1];
      if (i + 1 < current) {
        canvas.drawLine(a, b, gold);
        continue;
      }
      final steps = ((b - a).distance / 12).floor();
      for (var k = 1; k < steps; k++) {
        canvas.drawCircle(Offset.lerp(a, b, k / steps)!, 2, dot);
      }
    }
  }

  @override
  bool shouldRepaint(LeagueTrailPainter old) => old.current != current || old.points.length != points.length || old.points.last != points.last;
}
