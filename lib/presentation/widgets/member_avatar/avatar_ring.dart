import 'package:material_ui/material_ui.dart';

/// A ring in the person's own color around their picture, apart from it by a
/// see-through gap (the surface behind shows), as in social apps. The whole
/// thing keeps [size]; the picture inside gets [innerSize].
class AvatarRing extends StatelessWidget {
  final double size;
  final Color color;
  final Widget Function(double innerSize) builder;

  const AvatarRing({
    super.key,
    required this.size,
    required this.color,
    required this.builder,
  });

  /// Ring and gap width: a thin line, about 3 % of the avatar (1.3 px on a
  /// chat avatar), between 1 and 3 px.
  static double stroke(double size) => (size * 0.03).clamp(1.0, 3.0);

  static double innerSize(double size) => size - 4 * stroke(size);

  @override
  Widget build(BuildContext context) {
    final line = stroke(size);
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(line * 2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: line),
      ),
      child: builder(innerSize(size)),
    );
  }
}
