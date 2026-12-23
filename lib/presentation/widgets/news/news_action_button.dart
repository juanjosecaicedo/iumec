import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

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
          ? IconButton(
              tooltip: tooltip,
              onPressed: onPressed,
              style: IconButton.styleFrom(
                foregroundColor: color,
                minimumSize: const Size.square(44),
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: Icon(icon, size: 23),
            )
          : TextButton.icon(
              onPressed: onPressed,
              style: TextButton.styleFrom(
                foregroundColor: color,
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                textStyle: LuminaFaithDesignSystem.interText(14, weight: FontWeight.w600),
              ),
              icon: Icon(icon, size: 23, color: color),
              label: Text(text, maxLines: 1),
            ),
    );
  }
}
