import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/church_service.dart';
import 'church_service_timeline_item.dart';
import 'service_exception_banner_widget.dart';

class ChurchServiceDayCard extends StatelessWidget {
  final int day;
  final String dayName;
  final List<ChurchService> services;
  final bool isToday;
  final Color churchColor;

  const ChurchServiceDayCard({
    super.key,
    required this.day,
    required this.dayName,
    required this.services,
    required this.isToday,
    required this.churchColor,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final countLabel = services.length == 1
        ? context.tr('Servicio').toLowerCase()
        : context.tr('Cultos').toLowerCase();
    final servicesWithExc = services.where((s) => s.hasUpcomingException).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        border: Border.all(color: isToday ? cs.primary : cs.outlineVariant, width: isToday ? 1.5 : 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: isToday ? cs.primary : churchColor, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  Text(context.tr(dayName), style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w700, color: cs.onSurface)),
                  if (isToday) _buildTodayBadge(context, cs),
                ],
              ),
              Text('${services.length} $countLabel', style: Theme.of(context).textTheme.bodySmall!.copyWith(fontSize: 12, color: cs.onSurfaceVariant)),
            ],
          ),
          if (servicesWithExc.isNotEmpty) ...[
            const SizedBox(height: 6),
            ...servicesWithExc.map((s) => ServiceExceptionBannerWidget(
              exception: s.nextException!,
              serviceName: services.length > 1 ? s.name : null,
            )),
          ],
          const SizedBox(height: 12),
          Divider(height: 1, color: cs.outlineVariant),
          const SizedBox(height: 12),
          ...List.generate(
            services.length,
            (i) => ChurchServiceTimelineItem(
              service: services[i],
              isLast: i == services.length - 1,
              isHighlighted: isToday && i == 0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodayBadge(BuildContext context, ColorScheme cs) => Container(
    margin: const EdgeInsets.only(left: 8),
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull)),
    child: Text(context.tr('Hoy').toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: cs.primary, letterSpacing: 0.4)),
  );
}
