import 'package:material_ui/material_ui.dart';

/// A section's abbreviation in a ring: "V1", "C", "PC".
class ChartPartBadge extends StatelessWidget {
  final String label;
  final Color color;
  final double size;
  final Color? fill;

  /// Color of the letters; the ring's [color] when null.
  final Color? ink;

  const ChartPartBadge({
    super.key,
    required this.label,
    required this.color,
    this.size = 36,
    this.fill,
    this.ink,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill ?? Theme.of(context).colorScheme.surface,
        border: Border.all(color: color, width: 1.5),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: TextStyle(fontSize: size * 0.3, fontWeight: FontWeight.w700, color: ink ?? color),
      ),
    );
  }
}

/// The dark "×2" tag of a repeated part.
class ChartRepeatTag extends StatelessWidget {
  final int repeat;

  const ChartRepeatTag({super.key, required this.repeat});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(color: cs.onSurface, borderRadius: BorderRadius.circular(6)),
      child: Text(
        '×$repeat',
        style: TextStyle(fontSize: 10, height: 16 / 10, fontWeight: FontWeight.w700, color: cs.surface),
      ),
    );
  }
}
