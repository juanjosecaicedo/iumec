import 'package:material_ui/material_ui.dart';
import '../../daily_challenge/league/challenge_svg_path.dart';

/// One piece of a drawing: its SVG path, its color and, for lines, their width
/// (0 fills the shape).
typedef GameShape = ({String d, Color color, double stroke, double opacity});

/// Paints the games' drawings from their SVG paths, scaled to fit the widget.
class GameSvg extends StatelessWidget {
  final List<GameShape> shapes;

  /// The grid the paths are drawn on.
  final Size viewBox;
  final double width;
  final double height;

  const GameSvg(this.shapes, {super.key, required this.viewBox, required this.width, required this.height});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(size: Size(width, height), painter: _SvgPainter(shapes, viewBox)),
      );
}

/// Draws [shapes] on a canvas already scaled to their grid.
void paintGameShapes(Canvas canvas, List<GameShape> shapes) {
  for (final shape in shapes) {
    final paint = Paint()..color = shape.color.withValues(alpha: shape.color.a * shape.opacity);
    if (shape.stroke > 0) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = shape.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
    }
    canvas.drawPath(gamePath(shape.d), paint);
  }
}

final Map<String, Path> _paths = {};

/// The path of [d], read only once.
Path gamePath(String d) => _paths[d] ??= parseSvgPath(d);

class _SvgPainter extends CustomPainter {
  final List<GameShape> shapes;
  final Size viewBox;

  const _SvgPainter(this.shapes, this.viewBox);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / viewBox.width, size.height / viewBox.height);
    paintGameShapes(canvas, shapes);
  }

  @override
  bool shouldRepaint(_SvgPainter old) => old.shapes != shapes || old.viewBox != viewBox;
}
