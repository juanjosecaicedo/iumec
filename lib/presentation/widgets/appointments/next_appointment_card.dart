import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/appointment.dart';
import '../appointment_detail/appointment_status_badge.dart';
import 'appointment_labels.dart';

/// The highlighted card at the top: the next appointment, or a prompt to
/// book one when there is none.
class NextAppointmentCard extends StatelessWidget {
  final Appointment? appointment;
  final bool showBookButton;
  final ValueChanged<Appointment> onOpen;
  final VoidCallback onBook;

  const NextAppointmentCard({
    super.key,
    required this.appointment,
    required this.showBookButton,
    required this.onOpen,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ink = cs.onInverseSurface;
    final muted = ink.withValues(alpha: 0.75);
    final a = appointment;
    final when = a == null ? null : a.scheduledAt.toLocal();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.inverseSurface,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusXl - 4),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (a == null) ...[
          Icon(Icons.event_available_outlined, color: ink, size: 28),
          const SizedBox(height: 12),
          Text(context.tr('No tienes citas próximas'),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: ink)),
          const SizedBox(height: 4),
          Text(
            context.tr('Agenda un espacio con un pastor para consejería, oración u otra necesidad.'),
            style: TextStyle(fontSize: 14, height: 1.4, color: muted),
          ),
        ] else ...[
          Row(children: [
            Expanded(
              child: Text(context.tr('Próxima cita').toUpperCase(),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: muted)),
            ),
            AppointmentStatusBadge(status: a.status, label: a.statusLabel),
          ]),
          const SizedBox(height: 10),
          Text(AppointmentLabels.title(a), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: ink)),
          const SizedBox(height: 4),
          Text(
            '${AppointmentLabels.longDate(context, when!)} · ${AppointmentLabels.time(context, when)}',
            style: TextStyle(fontSize: 14, color: ink),
          ),
          Text(
            [a.typeLabel, if (a.type == AppointmentType.inPerson && a.location != null) a.location!].join(' · '),
            style: TextStyle(fontSize: 13, color: muted),
          ),
        ],
        if (a != null || showBookButton) ...[
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: a == null ? onBook : () => onOpen(a),
              icon: Icon(a == null ? Icons.add : Icons.arrow_forward, size: 18),
              label: Text(a == null ? context.tr('Agendar una cita') : context.tr('Ver detalle')),
            ),
          ),
        ],
      ]),
    );
  }
}
