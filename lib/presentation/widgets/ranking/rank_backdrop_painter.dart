import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../games/art/game_svg.dart';

/// Seconds of the 260 the backdrop lasts before starting over.
double _seconds(Animation<double> clock) => clock.value * 260;

/// There and back again, softly: from 0 to 1 in [half] seconds and back.
double _sway(double seconds, double half) => (1 - math.cos(seconds / half * math.pi)) / 2;

/// Covers the stage with the design's 390 × 420 drawing.
double _cover(Canvas canvas, Size size, {required bool bottom}) {
  final scale = math.max(size.width / 390, size.height / 420);
  canvas.translate((size.width - 390 * scale) / 2, bottom ? size.height - 420 * scale : 0);
  canvas.scale(scale);
  return scale;
}

/// Three beams of light and six sparkles.
class RankBeamsPainter extends CustomPainter {
  final Animation<double> clock;

  RankBeamsPainter(this.clock) : super(repaint: clock);

  static const _sparkles = [(36.0, 150.0, 1.2, 0.0), (118.0, 132.0, .8, .8), (262.0, 136.0, 1.0, 1.5), (352.0, 160.0, 1.3, .4), (70.0, 214.0, .7, 1.9), (330.0, 236.0, .8, 1.1)];

  @override
  void paint(Canvas canvas, Size size) {
    _cover(canvas, size, bottom: false);
    final t = _seconds(clock);
    final side = Paint()..color = Colors.white.withValues(alpha: .07);
    canvas.save();
    canvas.translate(195, 0);
    canvas.rotate((-5 + 10 * _sway(t, 5)) * math.pi / 180);
    canvas.translate(-195, 0);
    canvas.drawPath(gamePath('M60 -10 L-60 420 L110 420 Z'), side);
    canvas.drawPath(gamePath('M330 -10 L280 420 L450 420 Z'), side);
    canvas.restore();
    canvas.drawPath(gamePath('M180 -10 L210 -10 L290 420 L100 420 Z'), Paint()..color = GamePalette.goldLight.withValues(alpha: .13));

    for (final (x, y, scale, delay) in _sparkles) {
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(scale);
      canvas.drawPath(
        gamePath('M0 -6 L1.4 -1.4 L6 0 L1.4 1.4 L0 6 L-1.4 1.4 L-6 0 L-1.4 -1.4 Z'),
        Paint()..color = Colors.white.withValues(alpha: .35 + .65 * _sway(t + delay, 1.3)),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(RankBeamsPainter old) => old.clock != clock;
}

/// Two clouds and two hills.
class RankHillsPainter extends CustomPainter {
  final Animation<double> clock;
  final WordSkyColors colors;

  RankHillsPainter(this.clock, this.colors) : super(repaint: clock);

  static const _puffs = [(44.0, 150.0, 15.0), (66.0, 142.0, 20.0), (88.0, 152.0, 14.0), (322.0, 168.0, 12.0), (340.0, 162.0, 16.0)];

  @override
  void paint(Canvas canvas, Size size) {
    _cover(canvas, size, bottom: true);
    final cloud = Paint()..color = colors.cloud;
    canvas.save();
    canvas.translate(-30 + 70 * _sway(_seconds(clock), 13), 0);
    for (final (x, y, r) in _puffs) {
      canvas.drawCircle(Offset(x, y), r, cloud);
    }
    canvas.drawRRect(RRect.fromLTRBR(32, 148, 100, 166, const Radius.circular(9)), cloud);
    canvas.drawRRect(RRect.fromLTRBR(312, 166, 360, 181, const Radius.circular(7)), cloud);
    canvas.restore();
    canvas.drawPath(gamePath(_back), Paint()..color = colors.hill);
    canvas.drawPath(gamePath(_front), Paint()..color = colors.hillDeep);
  }

  static const _back = 'M0 330 C60 290 126.67 286.67 200 320 C273.33 353.33 336.67 345.33 390 296 L390 420 L0 420 Z';
  static const _front = 'M0 372 C80 344 160 342 240 366 C320 390 370 384.67 390 350 L390 420 L0 420 Z';

  @override
  bool shouldRepaint(RankHillsPainter old) => old.colors != colors || old.clock != clock;
}
