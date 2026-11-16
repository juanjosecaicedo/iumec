import 'package:material_ui/material_ui.dart';
import '../../core/l10n/app_strings.dart';
import '../../design_system.dart';
import '../../domain/entities/attendance_summary.dart';

class AttendanceSummaryCard extends StatelessWidget {
  final AttendanceSummary summary;
  const AttendanceSummaryCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          _StatItem(
            icon: Icons.local_fire_department_outlined,
            color: const Color(0xFFD97706),
            value: '${summary.streakWeeks}',
            label: context.tr('Racha (sem.)'),
          ),
          _StatItem(
            icon: Icons.check_circle_outline,
            color: LuminaFaithDesignSystem.primary,
            value: '${summary.totalAttendances}',
            label: context.tr('Total'),
          ),
          _StatItem(
            icon: Icons.church_outlined,
            color: const Color(0xFF1D4ED8),
            value: '${summary.totalServices}',
            label: context.tr('Cultos'),
          ),
          _StatItem(
            icon: Icons.event_outlined,
            color: const Color(0xFF6D28D9),
            value: '${summary.totalEvents}',
            label: context.tr('Eventos'),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _StatItem({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
