import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/reading_plan.dart';

class ReadingPlanDayTile extends StatelessWidget {
  final ReadingPlanDay day;
  final bool isCompleted;
  final VoidCallback onTap;

  const ReadingPlanDayTile({
    super.key,
    required this.day,
    required this.isCompleted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: isCompleted
              ? LuminaFaithDesignSystem.primary
              : cs.surfaceContainerHighest,
          foregroundColor: isCompleted ? Colors.white : cs.onSurface,
          child: isCompleted
              ? const Icon(Icons.check, size: 18)
              : Text('${day.dayNumber}'),
        ),
        title: Text(day.title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(day.scriptureReference,
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
