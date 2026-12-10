import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../providers/events_provider.dart';
import '../../screens/events/event_list_screen.dart';
import '../navigation_tab_indices.dart';
import 'home_featured_event_card.dart';
import 'home_featured_event_empty_card.dart';
import 'home_section_header.dart';

import '../../../core/l10n/app_strings.dart';
class HomeFeaturedEventSection extends StatelessWidget {
  final VoidCallback onViewChurches;
  const HomeFeaturedEventSection({super.key, required this.onViewChurches});

  @override
  Widget build(BuildContext context) {
    final eventsProvider = context.watch<EventsProvider>();

    Widget content;
    if (eventsProvider.status == EventsStatus.loading &&
        eventsProvider.events.isEmpty) {
      content = Container(
        height: 72,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    } else if (eventsProvider.events.isNotEmpty) {
      content = HomeFeaturedEventCard(
        event: eventsProvider.events.first,
        eventsProvider: eventsProvider,
      );
    } else {
      content = HomeFeaturedEventEmptyCard(onViewChurches: onViewChurches);
    }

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
        content,
        const SizedBox(height: LuminaFaithDesignSystem.spaceLg),
      ],
    );
  }
}
