import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/church_formatters.dart';
import '../../../design_system.dart';
import '../../../domain/entities/church_service.dart';
import 'service_audience_chip.dart';

/// One service in the weekly schedule: day (only on its first service), time
/// and name. The next service gets the active green.
class ChurchWeekScheduleRow extends StatelessWidget {
  final ChurchService service;
  final bool showDay;
  final bool isNext;
  final bool isLast;

  const ChurchWeekScheduleRow({
    super.key,
    required this.service,
    required this.showDay,
    required this.isNext,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final start = formatServiceTime(service.startTime);
    final end = service.endTime.trim().isEmpty ? null : formatServiceTime(service.endTime);
    final time = end != null && end != start ? '$start – $end' : start;
    final strong = isNext ? FontWeight.w600 : FontWeight.w400;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isNext ? cs.primaryContainer : null,
        border: isLast ? null : Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              showDay ? context.tr(service.dayName) : '',
              style: TextStyle(fontSize: 14, fontWeight: strong, color: isNext ? cs.primary : cs.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(time, style: TextStyle(fontSize: 14, fontWeight: strong, color: isNext ? cs.primary : cs.onSurface)),
                if (service.name.trim().isNotEmpty)
                  Text(service.name, style: TextStyle(fontSize: 12.5, color: isNext ? cs.primary : cs.onSurfaceVariant)),
                if (service.isSegmentedAudience) ...[
                  const SizedBox(height: 4),
                  ServiceAudienceChip(audience: service.targetAudience, highlighted: isNext),
                ],
              ],
            ),
          ),
          if (isNext)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusFull),
              ),
              child: Text(
                context.tr('Próximo'),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: cs.primary),
              ),
            ),
        ],
      ),
    );
  }
}
