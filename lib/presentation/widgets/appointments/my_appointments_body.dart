import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/my_appointments_provider.dart';
import '../../providers/new_appointment_provider.dart';
import '../daily_challenge/adaptive/challenge_breakpoints.dart';
import 'appointments_list_pane.dart';
import 'new_appointment_form.dart';

/// Phones and tablets in portrait: the list (booking opens its own screen).
/// From tablets in landscape up: the list beside the booking form.
class MyAppointmentsBody extends StatelessWidget {
  final int memberId;
  final ScrollController scrollController;

  const MyAppointmentsBody({super.key, required this.memberId, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final wide = ChallengeBreakpoints.isWide(constraints.maxWidth);
      final list = AppointmentsListPane(
        memberId: memberId,
        scrollController: scrollController,
        showBookButton: !wide,
      );
      if (!wide) return ChallengeReadable(child: list);

      final cs = Theme.of(context).colorScheme;
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: ChallengeBreakpoints.split),
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(width: 400, child: list),
            VerticalDivider(width: 1, color: cs.outlineVariant),
            Expanded(
              child: ChangeNotifierProvider(
                create: (_) => sl<NewAppointmentProvider>(),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(28, 20, 28, 0),
                    child: Text(
                      context.tr('Nueva cita'),
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: cs.onSurface),
                    ),
                  ),
                  Expanded(
                    child: NewAppointmentForm(
                      memberId: memberId,
                      popOnSuccess: false,
                      onCreated: () => context.read<MyAppointmentsProvider>().refresh(memberId),
                    ),
                  ),
                ]),
              ),
            ),
          ]),
        ),
      );
    });
  }
}
