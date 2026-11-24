import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/church_formatters.dart';
import '../../../design_system.dart';
import '../../../domain/entities/church_service.dart';

class ChurchServiceTimelineItem extends StatelessWidget {
  final ChurchService service;
  final bool isLast;
  final bool isHighlighted;

  const ChurchServiceTimelineItem({
    super.key,
    required this.service,
    required this.isLast,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final start = formatServiceTime(service.startTime);
    final end = service.endTime.trim().isNotEmpty ? formatServiceTime(service.endTime) : null;
    final desc = service.description?.trim() ?? '';

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(minWidth: 88),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isHighlighted ? cs.primaryContainer : cs.surfaceContainer,
              borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusDefault),
            ),
            child: Column(
              children: [
                Text(start, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: isHighlighted ? cs.primary : cs.onSurface)),
                if (end != null && end != start)
                  Text(end, style: TextStyle(fontSize: 10.5, color: isHighlighted ? cs.primary : cs.onSurfaceVariant)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(service.name, style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w600, color: cs.onSurface)),
                if (desc.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(desc, style: Theme.of(context).textTheme.bodySmall!.copyWith(fontSize: 12.5, color: cs.onSurfaceVariant)),
                ],
                if ((service.expectedAttendees ?? 0) > 0) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.people_outline, size: 13, color: cs.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Text('${service.expectedAttendees} ${context.tr('asistentes esperados')}', style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
