import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// A service or an event to come: its day, what it is, the time and the place.
class HomeAgendaRow extends StatelessWidget {
  final DateTime date;
  final String title;
  final String place;
  final VoidCallback onTap;

  const HomeAgendaRow({super.key, required this.date, required this.title, required this.place, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final locale = AppStrings.of(context).isEnglish ? 'en' : 'es_CO';
    // Within a week the weekday is enough; later on, the month tells more.
    final isSoon = date.difference(DateTime.now()).inDays < 7;
    final over = (isSoon ? DateFormat.E(locale) : DateFormat.MMM(locale))
        .format(date)
        .replaceAll('.', '')
        .toLowerCase();
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: cs.surfaceContainer,
                borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusMd),
              ),
              child: MediaQuery.withNoTextScaling(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      over,
                      style: LuminaFaithDesignSystem.interText(12, height: 1.15, color: cs.onSurfaceVariant),
                    ),
                    Text(
                      '${date.day}',
                      style: LuminaFaithDesignSystem.interText(17, weight: FontWeight.w700, height: 1.15),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$title, ${DateFormat('h:mm a', locale).format(date)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: LuminaFaithDesignSystem.interText(15, weight: FontWeight.w600, height: 1.4),
                  ),
                  if (place.isNotEmpty)
                    Text(
                      place,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LuminaFaithDesignSystem.interText(14, height: 1.4, color: cs.onSurfaceVariant),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded, size: 22, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
