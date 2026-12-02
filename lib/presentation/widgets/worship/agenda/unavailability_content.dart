import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_unavailability_provider.dart';
import '../../../../domain/entities/worship_unavailability.dart';
import '../common/worship_section_label.dart';
import 'unavailability_calendar.dart';
import 'unavailability_calendar_legend.dart';
import 'unavailability_tile.dart';

/// Scrollable body: explanation, calendar, legend and "Mis fechas".
class UnavailabilityContent extends StatelessWidget {
  final List<DateTime> serviceDates;
  const UnavailabilityContent({super.key, required this.serviceDates});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WorshipUnavailabilityProvider>();
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return RefreshIndicator(
      onRefresh: p.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            context.tr(
              'Quien programa verá estas fechas antes de invitarte. No cancelan servicios en los que ya estás.',
            ),
            style: TextStyle(fontSize: 14, color: muted),
          ),
          const SizedBox(height: 16),
          UnavailabilityCalendar(
            isUnavailable: p.isUnavailable,
            serviceDates: serviceDates,
          ),
          const SizedBox(height: 12),
          const UnavailabilityLegend(),
          const WorshipSectionLabel('Mis fechas'),
          if (p.items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(context.tr('No tienes fechas marcadas')),
              ),
            ),
          for (final item in p.items)
            UnavailabilityTile(
              item: item,
              onDelete: () => _delete(context, p, item),
            ),
        ],
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WorshipUnavailabilityProvider p,
    WorshipUnavailability item,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    if (await p.remove(item) || !context.mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          context.tr(p.actionError ?? 'No se pudo completar la acción.'),
        ),
      ),
    );
  }
}
