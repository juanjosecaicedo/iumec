import 'package:material_ui/material_ui.dart';

/// Initials in a circle: neutral by default, or filled with the person's own
/// [color] (chat avatars), with white or black initials, whichever reads better.
class WorshipAvatar extends StatelessWidget {
  final String name;
  final double size;
  final Color? color;

  const WorshipAvatar(this.name, {super.key, this.size = 40, this.color});

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    return (parts.length > 1 ? first + parts.last[0] : first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fill = color ?? cs.surfaceContainer;
    final ink = color == null
        ? cs.onSurface
        : ThemeData.estimateBrightnessForColor(fill) == Brightness.dark
        ? Colors.white
        : Colors.black;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
      child: Text(
        _initials,
        style: TextStyle(
          fontSize: size * 0.35,
          fontWeight: FontWeight.w600,
          color: ink,
        ),
      ),
    );
  }
}
