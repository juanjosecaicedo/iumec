import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

/// A card in the day panel: an icon (green when [done]), a title and a note.
/// Tappable when [onTap] is set.
class AttendanceDayRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool done;
  final VoidCallback? onTap;

  const AttendanceDayRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.done = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(LuminaFaithDesignSystem.radiusLg);
    return Material(
      color: cs.surface,
      shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: cs.outlineVariant)),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: done ? cs.primaryContainer : cs.surfaceContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: done ? cs.primary : cs.onSurfaceVariant),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: cs.onSurface)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
              ]),
            ),
            if (onTap != null) Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
          ]),
        ),
      ),
    );
  }
}
