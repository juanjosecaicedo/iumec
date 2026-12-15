import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/calendar_link.dart';
import '../../../core/utils/url_launcher_util.dart';
import '../../../domain/entities/appointment.dart';
import '../appointments/appointment_labels.dart';

/// What can be done now: join a confirmed virtual meeting, add it to the
/// calendar, reschedule or cancel while it is pending or confirmed; book
/// another once it is over.
class AppointmentDetailActions extends StatelessWidget {
  final Appointment appointment;
  final bool isCancelling;
  final VoidCallback onCancel;
  final VoidCallback? onReschedule;
  final VoidCallback? onBookAnother;

  const AppointmentDetailActions({
    super.key,
    required this.appointment,
    required this.isCancelling,
    required this.onCancel,
    this.onReschedule,
    this.onBookAnother,
  });

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final cs = Theme.of(context).colorScheme;
    const tall = Size.fromHeight(48);
    final link = a.meetingLink?.trim();
    final canJoin = a.type == AppointmentType.virtual && a.status == AppointmentStatus.confirmed &&
        link != null && link.isNotEmpty;

    if (!a.isCancellable) {
      if (onBookAnother == null) return const SizedBox.shrink();
      return OutlinedButton(
        style: OutlinedButton.styleFrom(minimumSize: tall),
        onPressed: onBookAnother,
        child: Text(context.tr('Agendar otra cita')),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (canJoin) ...[
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: tall),
          onPressed: () => openExternalUrl(link),
          icon: const Icon(Icons.videocam_outlined),
          label: Text(context.tr('Unirse a la reunión')),
        ),
        const SizedBox(height: 10),
      ],
      Row(children: [
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: tall),
            onPressed: () => openExternalUrl(googleCalendarLink(
              title: AppointmentLabels.title(a),
              start: a.scheduledAt,
              details: a.notes,
              location: a.type == AppointmentType.inPerson ? a.location : link,
            )),
            icon: const Icon(Icons.event_outlined, size: 18),
            label: Text(context.tr('Al calendario')),
          ),
        ),
        if (onReschedule != null) ...[
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: tall),
              onPressed: isCancelling ? null : onReschedule,
              icon: const Icon(Icons.update, size: 18),
              label: Text(context.tr('Reprogramar')),
            ),
          ),
        ],
      ]),
      const SizedBox(height: 6),
      TextButton(
        style: TextButton.styleFrom(foregroundColor: cs.error, minimumSize: tall),
        onPressed: isCancelling ? null : onCancel,
        child: Text(isCancelling ? context.tr('Cancelando...') : context.tr('Cancelar cita')),
      ),
    ]);
  }
}
