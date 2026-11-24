import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/church.dart';
import '../../providers/events_provider.dart';
import '../../screens/events/event_detail_screen.dart';
import '../../screens/events/event_list_screen.dart';
import '../events/event_card_widget.dart';

class ChurchUpcomingEventsSection extends StatelessWidget {
  final Church church;
  const ChurchUpcomingEventsSection({super.key, required this.church});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final margin = LuminaFaithDesignSystem.getPageMargin(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: margin),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr('Próximos Eventos'),
                style: Theme.of(context).textTheme.headlineSmall!.copyWith(fontWeight: FontWeight.bold),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EventListScreen(churchId: int.tryParse(church.id), churchName: church.name),
                  ),
                ),
                child: Text(context.tr('Ver Todos')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Consumer<EventsProvider>(
          builder: (context, provider, _) {
            if (provider.status == EventsStatus.loading) {
              return const SizedBox(height: 180, child: Center(child: CircularProgressIndicator()));
            }
            if (provider.events.isEmpty) return _buildEmptyState(context, cs, margin);
            return SizedBox(
              height: 280,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: margin),
                itemCount: provider.events.length,
                itemBuilder: (context, index) {
                  final event = provider.events[index];
                  return EventCardWidget(
                    event: event,
                    mode: EventCardMode.horizontalLarge,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => EventDetailScreen(event: event, provider: provider)),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, ColorScheme cs, double margin) => Padding(
    padding: EdgeInsets.symmetric(horizontal: margin, vertical: 12),
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusDefault),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(Icons.event_note, color: cs.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              context.tr('No hay eventos programados en esta sede.'),
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          ),
        ],
      ),
    ),
  );
}
