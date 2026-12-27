import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

/// The top face of a step, seen in perspective from the middle.
class RankPodiumTop extends StatelessWidget {
  final int rank;
  final double height;

  const RankPodiumTop({super.key, required this.rank, required this.height});

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(double.infinity, height), painter: _TopPainter(rank));
}

class _TopPainter extends CustomPainter {
  final int rank;

  const _TopPainter(this.rank);

  @override
  void paint(Canvas canvas, Size size) {
    final (left, right) = switch (rank) { 1 => (.08, .92), 2 => (.12, 1.0), _ => (0.0, .88) };
    canvas.drawPath(
      Path()
        ..moveTo(size.width * left, 0)
        ..lineTo(size.width * right, 0)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
      Paint()..color = GamePalette.podiumTop,
    );
  }

  @override
  bool shouldRepaint(_TopPainter old) => old.rank != rank;
}
