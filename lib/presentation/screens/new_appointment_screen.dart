import 'package:material_ui/material_ui.dart';
import '../../core/l10n/app_strings.dart';
import '../widgets/appointments/new_appointment_form.dart';
import '../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';

/// Booking an appointment on phones and tablets in portrait. Wide windows
/// show the same form beside the list instead.
class NewAppointmentScreen extends StatelessWidget {
  final int memberId;
  final VoidCallback? onCreated;

  const NewAppointmentScreen({super.key, required this.memberId, this.onCreated});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(context.tr('Nueva cita')),
      ),
      body: ChallengeReadable(
        child: NewAppointmentForm(memberId: memberId, onCreated: onCreated),
      ),
    );
  }
}
