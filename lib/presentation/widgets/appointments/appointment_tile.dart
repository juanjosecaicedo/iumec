import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/appointment.dart';
import '../appointment_detail/appointment_status_badge.dart';
import 'appointment_date_block.dart';
import 'appointment_labels.dart';

/// An appointment in the list: date, category, time and type, status.
class AppointmentTile extends StatelessWidget {
  final Appointment appointment;
  final VoidCallback onTap;

  const AppointmentTile({super.key, required this.appointment, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final a = appointment;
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
            AppointmentDateBlock(date: a.scheduledAt),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  AppointmentLabels.title(a),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: cs.onSurface),
                ),
                const SizedBox(height: 3),
                Text(
                  '${AppointmentLabels.time(context, a.scheduledAt.toLocal())} · ${a.typeLabel}',
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                AppointmentStatusBadge(status: a.status, label: a.statusLabel),
              ]),
            ),
            Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
          ]),
        ),
      ),
    );
  }
}
