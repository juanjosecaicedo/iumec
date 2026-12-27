import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Shapes of the podium laurel, on a 100 × 100 grid whose center is the avatar.
abstract final class PodiumLaurelShapes {
  /// Radius of the stem, just outside the avatar ring (radius 30).
  static const double stem = 38.5;

  /// Where each branch starts (bottom) and ends (top), in degrees.
  static const double from = 84;
  static const double to = -48;
  static const int pairs = 8;

  /// Stars in the opening by place: angle from the top, in degrees.
  static List<double> starAngles(int rank) => switch (rank) {
        1 => const [-23, 0, 23],
        2 => const [-12, 12],
        _ => const [0],
      };

  static double radians(double degrees) => degrees * math.pi / 180;

  static Offset polar(double radius, double degrees) =>
      Offset(radius * math.cos(radians(degrees)), radius * math.sin(radians(degrees)));

  /// Pointed leaf that grows from the origin to the right.
  static Path leaf(double length, double width) => Path()
    ..quadraticBezierTo(length * .42, -width, length, 0)
    ..quadraticBezierTo(length * .42, width, 0, 0)
    ..close();

  /// Five-pointed star centered on the origin.
  static Path star(double radius) => Path()
    ..addPolygon([for (var i = 0; i < 10; i++) polar(i.isEven ? radius : radius * .46, -90.0 + i * 36)], true);
}
