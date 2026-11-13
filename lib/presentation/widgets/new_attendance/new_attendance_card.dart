import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/attendance.dart';
import '../../providers/pending_attendance_provider.dart';
import 'pending_attendance_list.dart';

import '../../../core/l10n/app_strings.dart';
class NewAttendanceCard extends StatelessWidget {
  final PendingAttendanceProvider provider;
  final ValueChanged<AttendanceTargetType> onSelectType;
  final VoidCallback onRetry;
  final ValueChanged<PendingEvent> onSelectEvent;
  final ValueChanged<PendingService> onSelectService;

  const NewAttendanceCard({
    super.key,
    required this.provider,
    required this.onSelectType,
    required this.onRetry,
    required this.onSelectEvent,
    required this.onSelectService,
  });

  @override
  Widget build(BuildContext context) {
    final isSubmitting =
        provider.registerStatus == RegisterAttendanceStatus.submitting;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(
          LuminaFaithDesignSystem.getCardPadding(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                context.tr('Tipo de asistencia'),
                style: Theme.of(context).textTheme.labelMedium!.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            SegmentedButton<AttendanceTargetType>(
              segments: [
                ButtonSegment(
                  value: AttendanceTargetType.event,
                  label: Text(context.tr('Evento')),
                  icon: Icon(Icons.event_outlined),
                ),
                ButtonSegment(
                  value: AttendanceTargetType.service,
                  label: Text(context.tr('Servicio')),
                  icon: Icon(Icons.groups_outlined),
                ),
              ],
              selected: provider.type != null ? {provider.type!} : {},
              emptySelectionAllowed: true,
              onSelectionChanged: (s) {
                if (s.isNotEmpty) onSelectType(s.first);
              },
            ),
            const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
            if (isSubmitting)
              const Padding(
                padding: EdgeInsets.symmetric(
                  vertical: LuminaFaithDesignSystem.spaceLg,
                ),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              PendingAttendanceList(
                provider: provider,
                onRetry: onRetry,
                onSelectEvent: onSelectEvent,
                onSelectService: onSelectService,
              ),
          ],
        ),
      ),
    );
  }
}
