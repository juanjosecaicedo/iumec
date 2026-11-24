import 'package:material_ui/material_ui.dart';

/// Status pill: green when published, gray otherwise.
class VerseStatusBadge extends StatelessWidget {
  final String label;
  final bool active;

  const VerseStatusBadge({super.key, required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: active ? cs.primaryContainer : cs.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: active ? cs.primary : cs.onSurfaceVariant),
      ),
    );
  }
}

class VerseMetric extends StatelessWidget {
  final IconData icon;
  final int value;

  const VerseMetric({super.key, required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 15, color: color),
      const SizedBox(width: 4),
      Text('$value', style: TextStyle(fontSize: 13, color: color)),
    ]);
  }
}
