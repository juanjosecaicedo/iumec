import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../game/challenge_glyph.dart';
import '../game/challenge_glyph_paths.dart';

/// The cover icons of friend challenges as paths on a 24×24 grid.
abstract final class FriendCoverPaths {
  static Path of(String cover) => switch (cover) {
        'flame' => ChallengeGlyphPaths.of(ChallengeGlyphKind.flame),
        'bible' => _bible(),
        'crown' => _poly(const [Offset(3, 8), Offset(7, 12), Offset(12, 5), Offset(17, 12), Offset(21, 8), Offset(19, 19), Offset(5, 19)]),
        'mountain' => _poly(const [Offset(2, 20), Offset(9, 8), Offset(13, 14), Offset(16, 10), Offset(22, 20)]),
        'leaf' => _leaf(),
        _ => _star(),
      };

  static Path _poly(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  static Path _star() => _poly([
        for (var i = 0; i < 10; i++)
          Offset(
            12 + (i.isEven ? 9.5 : 4.2) * math.cos(-math.pi / 2 + i * math.pi / 5),
            12.5 + (i.isEven ? 9.5 : 4.2) * math.sin(-math.pi / 2 + i * math.pi / 5),
          ),
      ]);

  static Path _bible() => Path()
    ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(5, 3, 14, 18), const Radius.circular(2)))
    ..moveTo(8.5, 3)
    ..lineTo(8.5, 21)
    ..moveTo(12, 8)
    ..lineTo(16, 8)
    ..moveTo(14, 6)
    ..lineTo(14, 12);

  static Path _leaf() => Path()
    ..moveTo(5, 19)
    ..cubicTo(5, 11, 11, 5, 20, 5)
    ..cubicTo(20, 14, 14, 20, 6, 20)
    ..close()
    ..moveTo(5, 19)
    ..lineTo(12, 12);
}
