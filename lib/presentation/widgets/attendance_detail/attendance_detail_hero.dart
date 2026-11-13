import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/attendance.dart';
import '../attendance_card.dart';

class AttendanceDetailHero extends StatelessWidget {
  final Attendance attendance;
  const AttendanceDetailHero({super.key, required this.attendance});

  @override
  Widget build(BuildContext context) {
    const color = LuminaFaithDesignSystem.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, color.withValues(alpha: 0.75)],
        ),
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              attendance.type == AttendanceTargetType.event
                  ? Icons.event_outlined
                  : Icons.groups_outlined,
              color: Colors.white,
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
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  AttendanceCard.formatDate(attendance.date),
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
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
