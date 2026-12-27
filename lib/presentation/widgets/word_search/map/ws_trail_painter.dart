import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import 'ws_trail.dart';

/// The white band of the trail with its dots: green as far as the member has
/// walked ([green], along the path) and pale ahead.
class WsTrailPainter extends CustomPainter {
  final WsTrail trail;
  final double green;
  final Color band;
  final Color ahead;

  const WsTrailPainter({required this.trail, required this.green, required this.band, required this.ahead});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      trail.path,
      Paint()
        ..color = band.withValues(alpha: .8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22
        ..strokeCap = StrokeCap.round,
    );
    final walked = Paint()..color = GamePalette.trail;
    final waiting = Paint()..color = ahead;
    for (final metric in trail.path.computeMetrics()) {
      for (var d = 0.0; d <= metric.length; d += 15.1) {
        final at = metric.getTangentForOffset(d)?.position;
        if (at != null) canvas.drawCircle(at, 3.5, d <= green ? walked : waiting);
      }
    }
  }

  @override
  bool shouldRepaint(WsTrailPainter old) => old.trail != trail || old.green != green || old.band != band || old.ahead != ahead;
}
