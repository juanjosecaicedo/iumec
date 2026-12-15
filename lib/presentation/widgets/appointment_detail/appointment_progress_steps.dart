import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/appointment.dart';

/// Requested → Confirmed → Completed, filled up to where the appointment is.
/// Cancelled, rejected and absent appointments show why instead.
class AppointmentProgressSteps extends StatelessWidget {
  final Appointment appointment;
  const AppointmentProgressSteps({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final a = appointment;
    final stopped = switch (a.status) {
      AppointmentStatus.cancelled => (context.tr('La cita fue cancelada.'), null),
      AppointmentStatus.rejected => (context.tr('La cita no fue aprobada.'), a.rejectionReason),
      AppointmentStatus.absent => (context.tr('No asististe a esta cita.'), a.absenceReason),
      _ => null,
    };
    if (stopped != null) {
      final (title, reason) = stopped;
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: cs.onSurface)),
          if (reason != null && reason.trim().isNotEmpty)
            Text(reason, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
        ]),
      );
    }

    final reached = switch (a.status) {
      AppointmentStatus.completed => 3,
      AppointmentStatus.confirmed => 2,
      _ => 1,
    };
    final labels = [context.tr('Solicitada'), context.tr('Confirmada'), context.tr('Completada')];

    Widget step(int i) {
      final done = i < reached;
      return Column(children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: done ? cs.onSurface : cs.surface,
            shape: BoxShape.circle,
            border: done ? null : Border.all(color: cs.outline, width: 1.5),
          ),
          child: done ? Icon(Icons.check, size: 16, color: cs.surface) : null,
        ),
        const SizedBox(height: 6),
        Text(labels[i], style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
            color: done ? cs.onSurface : cs.onSurfaceVariant)),
      ]);
    }

    Widget line(int i) => Expanded(
          child: Container(
            height: 2,
            margin: const EdgeInsets.only(bottom: 22),
            color: i < reached - 1 ? cs.onSurface : cs.outlineVariant,
          ),
        );

    return Semantics(
      label: '${context.tr('Estado')}: ${labels[reached - 1]}',
      child: Row(children: [step(0), line(0), step(1), line(1), step(2)]),
    );
  }
}
