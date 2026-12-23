import 'package:material_ui/material_ui.dart';

/// Like, comment, share or save. Without [label] only the icon shows.
class NewsActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final String? label;
  final bool active;
  final VoidCallback onPressed;

  const NewsActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.label,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = active ? cs.primary : cs.onSurface;
    final text = label;
    return Semantics(
      toggled: active,
      child: text == null
          ? IconButton(tooltip: tooltip, onPressed: onPressed, color: color, icon: Icon(icon, size: 22))
          : TextButton.icon(
              onPressed: onPressed,
              style: TextButton.styleFrom(
                foregroundColor: color,
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              icon: Icon(icon, size: 22),
              label: Text(text, maxLines: 1),
            ),
    );
  }
}
