import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/home_formatters.dart';
import '../../../design_system.dart';
import '../../../domain/entities/public_event.dart';
import '../../providers/events_provider.dart';
import '../../screens/events/event_detail_screen.dart';
import 'home_featured_event_badge.dart';
import 'home_featured_event_details.dart';

class HomeFeaturedEventCard extends StatelessWidget {
  final PublicEvent event;
  final EventsProvider eventsProvider;

  const HomeFeaturedEventCard({
    super.key,
    required this.event,
    required this.eventsProvider,
  });

  @override
  Widget build(BuildContext context) {
    final start = event.startDate;
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider.value(
            value: eventsProvider,
            child: EventDetailScreen(event: event),
          ),
        ),
      ),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LuminaFaithDesignSystem.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: LuminaFaithDesignSystem.cardBorderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            HomeFeaturedEventBadge(
              month: shortMonthLabel(start.month),
              day: start.day.toString(),
              weekday: shortWeekdayLabel(start.weekday),
            ),
            const SizedBox(width: 14),
            Expanded(child: HomeFeaturedEventDetails(event: event)),
            const SizedBox(width: 6),
            const CircleAvatar(
              radius: 16,
              backgroundColor: LuminaFaithDesignSystem.surfaceContainerLow,
              child: Icon(
                Icons.chevron_right,
                size: 18,
                color: LuminaFaithDesignSystem.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
