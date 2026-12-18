import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/attendance.dart';
import '../../providers/pending_attendance_provider.dart';
import '../churches/service_audience_chip.dart';
import 'pending_attendance_error_view.dart';
import 'pending_attendance_tile.dart';

class PendingAttendanceList extends StatelessWidget {
  final PendingAttendanceProvider provider;
  final VoidCallback onRetry;
  final ValueChanged<PendingEvent> onSelectEvent;
  final ValueChanged<PendingService> onSelectService;

  const PendingAttendanceList({
    super.key,
    required this.provider,
    required this.onRetry,
    required this.onSelectEvent,
    required this.onSelectService,
  });

  @override
  Widget build(BuildContext context) {
    if (provider.type == null) return const SizedBox();
    if (provider.status == PendingAttendanceStatus.loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (provider.status == PendingAttendanceStatus.error) {
      return PendingAttendanceErrorView(
        message: provider.error ?? 'Error al cargar la lista.',
        onRetry: onRetry,
      );
    }

    final isEvent = provider.type == AttendanceTargetType.event;
    final items = isEvent ? provider.events : provider.services;
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            isEvent
                ? 'No tienes eventos pendientes por registrar.'
                : 'No tienes servicios pendientes por registrar.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            isEvent ? 'Eventos pendientes' : 'Servicios pendientes',
            style: Theme.of(context).textTheme.labelMedium!.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (isEvent)
          ...provider.events.map(
            (e) => PendingAttendanceTile(
              icon: Icons.event_outlined,
              title: e.title,
              subtitle: e.location ?? e.category,
              onTap: () => onSelectEvent(e),
            ),
          )
        else
          ...provider.services.map(
            (s) => PendingAttendanceTile(
              icon: Icons.groups_outlined,
              title: s.name,
              subtitle:
                  '${s.dayLabel} · ${s.startTime.substring(0, 5)} - '
                  '${s.endTime.substring(0, 5)}',
              badge: s.isSegmentedAudience
                  ? ServiceAudienceChip(audience: s.targetAudience)
                  : null,
              onTap: () => onSelectService(s),
            ),
          ),
      ],
    );
  }
}
