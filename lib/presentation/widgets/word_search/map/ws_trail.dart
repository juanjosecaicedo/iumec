import 'package:material_ui/material_ui.dart';

/// Where the levels stand and the path that joins them, climbing from the
/// first one, at the bottom. With a gate the path goes on to the next world,
/// past its padlock.
class WsTrail {
  final double width;
  final int count;
  final bool gate;
  final double height;

  /// Centre of each level and, at the end, of the gate.
  final List<Offset> points;
  final Path path;

  /// How far along the path each point is.
  final List<double> reach;

  const WsTrail._(this.width, this.count, this.gate, this.height, this.points, this.path, this.reach);

  static const double _row = 78;
  static const double _bottom = 52;
  static const double _side = 76;

  /// From the last level up to the padlock and to the gate.
  static const double lockUp = 116;
  static const double _gateUp = 214;

  factory WsTrail(double width, int count, {required bool gate}) {
    // Room for the pin over the highest point.
    final height = 104 + (gate ? _gateUp : 0) + (count - 1) * _row + _bottom;
    final points = [
      for (var i = 0; i < count; i++)
        Offset(switch (i % 4) { 0 => _side, 2 => width - _side, _ => width / 2 }, height - _bottom - i * _row),
    ];
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    final reach = [0.0];
    double measured() => path.computeMetrics().fold(0.0, (sum, m) => sum + m.length);
    for (var i = 0; i < count - 1; i++) {
      final before = points[i == 0 ? 0 : i - 1], a = points[i], b = points[i + 1];
      final after = i + 2 < count ? points[i + 2] : b;
      final c1 = a + (b - before) / 6, c2 = b - (after - a) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, b.dx, b.dy);
      reach.add(measured());
    }
    if (gate) {
      final last = points.last, middle = width / 2, lock = last.dy - lockUp;
      final end = Offset(88, last.dy - _gateUp);
      path
        ..cubicTo(last.dx - 65, last.dy - 26, middle - 45, last.dy - 74, middle, lock)
        ..cubicTo(middle + 45, lock - 42, end.dx + 86, end.dy + 8, end.dx, end.dy);
      points.add(end);
      reach.add(measured());
    }
    return WsTrail._(width, count, gate, height, points, path, reach);
  }

  bool fits(double width, int count, {required bool gate}) => width == this.width && count == this.count && gate == this.gate;

  /// Along the path, between points [a] and [b].
  double between(int a, int b, double t) => reach[a] + (reach[b] - reach[a]) * t;

  Offset at(double distance) {
    for (final metric in path.computeMetrics()) {
      return metric.getTangentForOffset(distance.clamp(0.0, metric.length))?.position ?? points.first;
    }
    return points.first;
  }
}
