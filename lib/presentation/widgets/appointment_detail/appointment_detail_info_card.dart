import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/appointment.dart';
import '../appointments/appointment_labels.dart';

/// Date, time, type, place or link, who attends the member, and their notes.
class AppointmentDetailInfoCard extends StatelessWidget {
  final Appointment appointment;
  const AppointmentDetailInfoCard({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final a = appointment;
    final when = a.scheduledAt.toLocal();
    final rows = <(String, String)>[
      (context.tr('Fecha'), AppointmentLabels.longDate(context, when)),
      (context.tr('Hora'), AppointmentLabels.time(context, when)),
      (context.tr('Modalidad'), a.typeLabel),
      if (a.type == AppointmentType.inPerson && (a.location ?? '').trim().isNotEmpty)
        (context.tr('Lugar'), a.location!),
      if (a.type == AppointmentType.virtual && (a.meetingLink ?? '').trim().isNotEmpty)
        (context.tr('Enlace'), a.meetingLink!),
      if (a.assignee != null)
        (context.tr('Con'), a.assignee!.isPastor ? '${a.assignee!.fullName} · Pastor' : a.assignee!.fullName),
    ];
    final notes = a.notes?.trim();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var i = 0; i < rows.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: i == rows.length - 1 && (notes == null || notes.isEmpty)
                  ? null
                  : Border(bottom: BorderSide(color: cs.outlineVariant)),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 96, child: Text(rows[i].$1, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant))),
              Expanded(child: SelectableText(rows[i].$2, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: cs.onSurface))),
            ]),
          ),
        if (notes != null && notes.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.tr('Tus notas'), style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
              const SizedBox(height: 4),
              Text(notes, style: TextStyle(fontSize: 14, height: 1.4, color: cs.onSurface)),
            ]),
          ),
      ]),
    );
  }
}
