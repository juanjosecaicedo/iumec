import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/appointment.dart';
import '../appointments/appointment_date_block.dart';
import '../appointments/appointment_labels.dart';
import '../daily_challenge/adaptive/challenge_breakpoints.dart';
import 'appointment_detail_actions.dart';
import 'appointment_detail_info_card.dart';
import 'appointment_progress_steps.dart';
import 'appointment_status_badge.dart';

/// One appointment: date and status, how far it has gone, its details, and
/// what can be done with it now.
class AppointmentDetailContent extends StatelessWidget {
  final Appointment appointment;
  final bool isCancelling;
  final VoidCallback onCancel;
  final VoidCallback? onReschedule;
  final VoidCallback? onBookAnother;

  const AppointmentDetailContent({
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
    return ChallengeReadable(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
        children: [
          Row(children: [
            AppointmentDateBlock(date: a.scheduledAt, inverse: true, width: 60),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  AppointmentLabels.title(a),
                  style: TextStyle(fontSize: 24, height: 1.25, fontWeight: FontWeight.w700, color: cs.onSurface),
                ),
                const SizedBox(height: 6),
                AppointmentStatusBadge(status: a.status, label: a.statusLabel),
              ]),
            ),
          ]),
          const SizedBox(height: 22),
          AppointmentProgressSteps(appointment: a),
          const SizedBox(height: 22),
          AppointmentDetailInfoCard(appointment: a),
          const SizedBox(height: 20),
          AppointmentDetailActions(
            appointment: a,
            isCancelling: isCancelling,
            onCancel: onCancel,
            onReschedule: onReschedule,
            onBookAnother: onBookAnother,
          ),
        ],
      ),
    );
  }
}
