import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/appointment.dart';
import 'appointment_labels.dart';

/// The bar fixed under the booking form: what is being requested, and the
/// button that sends it.
class AppointmentSubmitBar extends StatelessWidget {
  final AppointmentCategory? category;
  final AppointmentType type;
  final DateTime? date;
  final TimeOfDay? time;
  final bool submitting;
  final VoidCallback onSubmit;

  const AppointmentSubmitBar({
    super.key,
    required this.category,
    required this.type,
    required this.date,
    required this.time,
    required this.submitting,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final d = date, t = time;
    final parts = [
      if (category != null) category!.name,
      context.tr(type == AppointmentType.inPerson ? 'Presencial' : 'Virtual'),
      if (d != null) AppointmentLabels.shortDate(context, d),
      if (t != null) t.format(context),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(
            parts.join(' · '),
            textAlign: TextAlign.center,
            maxLines: 2,
            style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 10),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            onPressed: submitting ? null : onSubmit,
            child: submitting
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(context.tr('Solicitar cita')),
          ),
        ]),
      ),
    );
  }
}
