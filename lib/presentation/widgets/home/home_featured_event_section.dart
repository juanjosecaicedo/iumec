import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../providers/events_provider.dart';
import '../../screens/events/event_list_screen.dart';
import '../navigation_tab_indices.dart';
import 'home_featured_event_card.dart';
import 'home_section_header.dart';

import '../../../core/l10n/app_strings.dart';

class HomeFeaturedEventSection extends StatelessWidget {
  final VoidCallback onViewChurches;
  const HomeFeaturedEventSection({super.key, required this.onViewChurches});

  @override
  Widget build(BuildContext context) {
    final eventsProvider = context.watch<EventsProvider>();
    if (eventsProvider.events.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          title: context.tr('Próximos Eventos'),
          onAction: () => NavigationShellScope.openOrPush(
            context,
            tabIndex: NavigationTabIndex.events,
            fallback: (_) => const EventListScreen(),
          ),
        ),
        HomeFeaturedEventCard(
          event: eventsProvider.events.first,
          eventsProvider: eventsProvider,
        ),
        const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
      ],
    );
  }
}
