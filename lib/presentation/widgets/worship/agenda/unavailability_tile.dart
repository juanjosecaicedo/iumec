import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_unavailability.dart';
import '../common/worship_badge.dart';

/// One row of "Mis fechas": reason, range, number of days and delete.
class UnavailabilityTile extends StatelessWidget {
  final WorshipUnavailability item;
  final VoidCallback onDelete;

  const UnavailabilityTile({
    super.key,
    required this.item,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final fmt = DateFormat('d MMM', locale);
    final first = fmt.format(item.startsAt).replaceAll('.', '');
    final last = fmt.format(item.endsAt).replaceAll('.', '');
    final reason = item.reason;
    final days = item.days;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reason == null || reason.isEmpty
                      ? context.tr('No disponible')
                      : reason,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  days == 1 ? first : '$first – $last',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          WorshipBadge('$days ${context.tr(days == 1 ? 'día' : 'días')}'),
          IconButton(
            tooltip: context.tr('Eliminar fechas'),
            icon: const Icon(Icons.delete_outline),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
