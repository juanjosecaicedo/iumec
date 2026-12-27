import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import 'friend_cover_paths.dart';

/// The drawing of the cover a member picked for a friend challenge.
class FriendCoverIcon extends StatelessWidget {
  final String cover;
  final double size;
  final Color color;
  final double stroke;

  const FriendCoverIcon({super.key, required this.cover, required this.size, this.color = Colors.white, this.stroke = 1.9});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: CustomPaint(size: Size.square(size), painter: _CoverPainter(cover, color, stroke)));
}

/// The cover's drawing on a square: over a darker tone of its color, or in
/// its color over white ([light]).
class FriendCoverTile extends StatelessWidget {
  final String cover;
  final double size;
  final bool light;

  const FriendCoverTile({super.key, required this.cover, this.size = 52, this.light = false});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: light ? Colors.white : GamePalette.cover(cover).deep, borderRadius: BorderRadius.circular(size * .3)),
        child: FriendCoverIcon(cover: cover, size: size * .58, color: light ? LuminaFaithDesignSystem.friendCover(cover) : Colors.white),
      );
}

class _CoverPainter extends CustomPainter {
  final String cover;
  final Color color;
  final double stroke;

  const _CoverPainter(this.cover, this.color, this.stroke);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    canvas.drawPath(
      FriendCoverPaths.of(cover),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_CoverPainter old) => old.cover != cover || old.color != color || old.stroke != stroke;
}
