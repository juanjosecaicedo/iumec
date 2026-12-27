import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../games/art/game_svg.dart';

/// The cell as a house with a window for each member: the lit ones already
/// answered today. Past [most] members the windows would be too small.
class CellHouse extends StatelessWidget {
  final int members;
  final int lit;

  const CellHouse({super.key, required this.members, required this.lit});

  static const int most = 20;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: CustomPaint(size: const Size(206, 165), painter: _HousePainter(math.min(members, most), lit)));
}

class _HousePainter extends CustomPainter {
  final int windows;
  final int lit;

  const _HousePainter(this.windows, this.lit);

  static const List<GameShape> _walls = [
    (d: 'M0 168 C73 149 147 149 220 168 L220 176 L0 176 Z', color: GamePalette.cellDeep, stroke: 0, opacity: 1),
    (d: 'M44 60 H176 V164 H44 Z', color: GamePalette.wall, stroke: 0, opacity: 1),
    (d: 'M110 6 L196 66 L24 66 Z', color: GamePalette.streakDay, stroke: 0, opacity: 1),
    (d: 'M110 6 L196 66 L110 66 Z', color: GamePalette.rust, stroke: 0, opacity: 1),
    (d: 'M98 144 H122 V164 H98 Z', color: GamePalette.log, stroke: 0, opacity: 1),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 220);
    paintGameShapes(canvas, _walls);
    if (windows <= 0) return;
    // Four to a row; more rows are closer together, always over the door.
    final rows = (windows / 4).ceil();
    final step = math.min(24.0, 72 / rows);
    final height = step * 2 / 3;
    final on = Paint()..color = GamePalette.goldLight;
    final off = Paint()..color = GamePalette.cellDeep;
    for (var i = 0; i < windows; i++) {
      final box = Rect.fromLTWH(61.0 + (i % 4) * 27, 72.0 + (i ~/ 4) * step, 17, height);
      canvas.drawRRect(RRect.fromRectAndRadius(box, const Radius.circular(3)), i < lit ? on : off);
    }
  }

  @override
  bool shouldRepaint(_HousePainter old) => old.windows != windows || old.lit != lit;
}
