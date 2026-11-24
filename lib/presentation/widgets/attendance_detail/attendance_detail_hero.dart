import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/attendance.dart';
import '../attendance_card.dart';

class AttendanceDetailHero extends StatelessWidget {
  final Attendance attendance;
  const AttendanceDetailHero({super.key, required this.attendance});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: cs.surfaceContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              attendance.type == AttendanceTargetType.event
                  ? Icons.event_outlined
                  : Icons.groups_outlined,
              color: cs.onSurface,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attendance.title,
                  style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                    color: cs.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  AttendanceCard.formatDate(attendance.date),
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
