import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

/// Like, comment, share or save: an icon, with its total beside it if any.
class NewsActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final int count;
  final bool active;
  final VoidCallback onPressed;

  const NewsActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.count = 0,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      toggled: active,
      child: Tooltip(
        message: tooltip,
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: active ? cs.primary : cs.onSurface,
            minimumSize: const Size(44, 44),
            padding: const EdgeInsets.symmetric(horizontal: 9),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            textStyle: LuminaFaithDesignSystem.interText(14, weight: FontWeight.w600),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 26, color: active ? cs.primary : cs.onSurface),
              if (count > 0) ...[const SizedBox(width: 6), Text('$count')],
            ],
          ),
        ),
      ),
    );
  }
}
