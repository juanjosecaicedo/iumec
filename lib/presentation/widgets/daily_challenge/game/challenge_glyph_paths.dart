import 'package:material_ui/material_ui.dart';
import 'challenge_glyph.dart';

/// The design's SVG icons as paths on a 24×24 grid.
abstract final class ChallengeGlyphPaths {
  static Path of(ChallengeGlyphKind kind) => switch (kind) {
        ChallengeGlyphKind.flame => _flame(),
        ChallengeGlyphKind.shield => _shield(),
        ChallengeGlyphKind.medal => _medal(),
        ChallengeGlyphKind.gift => _gift(),
        ChallengeGlyphKind.flag => _flag(),
      };

  // M12 22c4 0 7-3 7-7 0-4-3-6-4-10-2 2-3 4-3 6-1-1-2-2-2-4-2 2-5 5-5 8 0 4 3 7 7 7z
  static Path _flame() => Path()
    ..moveTo(12, 22)
    ..cubicTo(16, 22, 19, 19, 19, 15)
    ..cubicTo(19, 11, 16, 9, 15, 5)
    ..cubicTo(13, 7, 12, 9, 12, 11)
    ..cubicTo(11, 10, 10, 9, 10, 7)
    ..cubicTo(8, 9, 5, 12, 5, 15)
    ..cubicTo(5, 19, 8, 22, 12, 22)
    ..close();

  // M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6z
  static Path _shield() => Path()
    ..moveTo(12, 3)
    ..lineTo(20, 6)
    ..lineTo(20, 12)
    ..cubicTo(20, 17, 16.5, 20, 12, 21)
    ..cubicTo(7.5, 20, 4, 17, 4, 12)
    ..lineTo(4, 6)
    ..close();

  // circle(12, 9, r6) + M8.5 14L7 22l5-3 5 3-1.5-8
  static Path _medal() => Path()
    ..addOval(Rect.fromCircle(center: const Offset(12, 9), radius: 6))
    ..moveTo(8.5, 14)
    ..lineTo(7, 22)
    ..lineTo(12, 19)
    ..lineTo(17, 22)
    ..lineTo(15.5, 14);

  // A box with its lid, a ribbon down the middle and a bow on top.
  static Path _gift() => Path()
    ..addRRect(RRect.fromLTRBR(4, 11, 20, 21, const Radius.circular(1.5)))
    ..addRRect(RRect.fromLTRBR(3, 7, 21, 11, const Radius.circular(1.5)))
    ..moveTo(12, 7)
    ..lineTo(12, 21)
    ..moveTo(12, 7)
    ..cubicTo(10, 3, 6, 4, 8, 7)
    ..moveTo(12, 7)
    ..cubicTo(14, 3, 18, 4, 16, 7);

  // A pole with a pennant.
  static Path _flag() => Path()
    ..moveTo(5, 21)
    ..lineTo(5, 4)
    ..lineTo(17, 4)
    ..lineTo(15, 8.5)
    ..lineTo(17, 13)
    ..lineTo(5, 13);
}
