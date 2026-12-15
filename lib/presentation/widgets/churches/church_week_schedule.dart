import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/church_service.dart';
import '../../../domain/entities/next_church_service.dart';
import 'church_week_schedule_row.dart';
import 'service_exception_banner_widget.dart';

/// The church's weekly services in one card, the next one marked, followed by
/// any upcoming change (cancelled or moved services).
class ChurchWeekSchedule extends StatelessWidget {
  final List<ChurchService> services;
  const ChurchWeekSchedule({super.key, required this.services});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final sorted = [...services]
      ..sort((a, b) {
        final byDay = a.day.compareTo(b.day);
        return byDay != 0 ? byDay : a.startTime.compareTo(b.startTime);
      });
    final next = NextChurchService.find(services, DateTime.now());
    final withChanges = sorted.where((s) => s.hasUpcomingException).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr('Cultos y reuniones'),
          style: Theme.of(context).textTheme.headlineSmall!.copyWith(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        if (sorted.isEmpty)
          Text(
            context.tr('Horarios por confirmar con la sede'),
            style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
              border: Border.all(color: cs.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(children: [
              for (var i = 0; i < sorted.length; i++)
                ChurchWeekScheduleRow(
                  service: sorted[i],
                  showDay: i == 0 || sorted[i - 1].day != sorted[i].day,
                  isNext: next?.service.id == sorted[i].id,
                  isLast: i == sorted.length - 1,
                ),
            ]),
          ),
        for (final s in withChanges)
          ServiceExceptionBannerWidget(
            exception: s.nextException!,
            serviceName: sorted.length > 1 ? s.name : null,
          ),
      ],
    );
  }
}
