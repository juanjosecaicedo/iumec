import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import 'friend_cover_paths.dart';

/// The cover a member picked for a friend challenge: a solid tint and its icon.
/// These are user-chosen covers (like verse themes), so they keep their palette.
class FriendCover extends StatelessWidget {
  final String cover;
  final double width;
  final double height;
  final double radius;
  final double iconSize;
  final Widget? child;

  const FriendCover({
    super.key,
    required this.cover,
    this.width = 52,
    this.height = 52,
    this.radius = 14,
    this.iconSize = 24,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: LuminaFaithDesignSystem.friendCover(cover), borderRadius: BorderRadius.circular(radius)),
      child: child ??
          Center(
            child: SizedBox.square(
              dimension: iconSize,
              child: CustomPaint(painter: _CoverPainter(cover)),
            ),
          ),
    );
  }
}

class _CoverPainter extends CustomPainter {
  final String cover;

  const _CoverPainter(this.cover);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    canvas.drawPath(
      FriendCoverPaths.of(cover),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_CoverPainter old) => old.cover != cover;
}
