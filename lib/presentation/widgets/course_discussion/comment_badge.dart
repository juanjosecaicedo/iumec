import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

/// A small pill: green (primaryContainer) when [active], gray otherwise.
class CommentBadge extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool active;

  const CommentBadge({super.key, required this.label, this.icon, this.active = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fg = active ? cs.primary : cs.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: active ? cs.primaryContainer : cs.surfaceContainer,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 12, color: fg), const SizedBox(width: 3)],
          Text(label, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: fg)),
        ],
      ),
    );
  }
}
