import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/appointment.dart';
import '../../providers/my_appointments_provider.dart';
import '../member_list/member_list_navigation.dart';
import 'appointment_labels.dart';
import 'appointment_tile.dart';
import 'next_appointment_card.dart';

/// The next appointment (or a prompt to book one), any other upcoming ones,
/// then the history, newest first.
class AppointmentsListPane extends StatelessWidget {
  final int memberId;
  final ScrollController scrollController;
  final bool showBookButton;

  const AppointmentsListPane({
    super.key,
    required this.memberId,
    required this.scrollController,
    required this.showBookButton,
  });

  @override
  Widget build(BuildContext context) {
    final list = context.watch<MyAppointmentsProvider>();
    final cs = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final upcoming = list.items.where((a) => AppointmentLabels.isUpcoming(a, now)).toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    final history = list.items.where((a) => !AppointmentLabels.isUpcoming(a, now)).toList()
      ..sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));
    final margin = LuminaFaithDesignSystem.getPageMargin(context);

    Widget header(String text, int count) => Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 10),
          child: Row(children: [
            Expanded(child: Text(text, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: cs.onSurface))),
            Text('$count', style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
          ]),
        );

    Widget tile(Appointment a) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppointmentTile(
            appointment: a,
            onTap: () => openAppointmentDetailScreen(context, appointmentId: a.id, memberId: memberId),
          ),
        );

    return RefreshIndicator(
      onRefresh: () => list.refresh(memberId),
      child: ListView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(margin, 16, margin, 40),
        children: [
          if (list.loading)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
          else ...[
            NextAppointmentCard(
              appointment: upcoming.firstOrNull,
              showBookButton: showBookButton,
              onOpen: (a) => openAppointmentDetailScreen(context, appointmentId: a.id, memberId: memberId),
              onBook: () => openNewAppointmentScreen(context, memberId: memberId),
            ),
            if (upcoming.length > 1) ...[
              header(context.tr('También próximas'), upcoming.length - 1),
              ...upcoming.skip(1).map(tile),
            ],
            if (list.error != null && list.items.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Column(children: [
                  Text(list.error!, textAlign: TextAlign.center, style: TextStyle(color: cs.onSurfaceVariant)),
                  TextButton(onPressed: () => list.refresh(memberId), child: Text(context.tr('Reintentar'))),
                ]),
              ),
            if (history.isNotEmpty) ...[
              header(context.tr('Historial'), history.length),
              ...history.map(tile),
            ],
            if (list.loadingMore)
              const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
          ],
        ],
      ),
    );
  }
}
