import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../providers/events_provider.dart';
import 'home_featured_event_section.dart';
import 'home_featured_news_section.dart';

class HomeFeaturedSections extends StatelessWidget {
  final bool isTwoColumn;
  final ValueChanged<int> onNavigateToTab;

  const HomeFeaturedSections({
    super.key,
    required this.isTwoColumn,
    required this.onNavigateToTab,
  });

  @override
  Widget build(BuildContext context) {
    final hasEvents = context.watch<EventsProvider>().events.isNotEmpty;
    if (isTwoColumn && hasEvents) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: HomeFeaturedEventSection(
              onViewChurches: () => onNavigateToTab(1),
            ),
          ),
          const SizedBox(width: LuminaFaithDesignSystem.spaceMd),
          const Expanded(child: HomeFeaturedNewsSection()),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasEvents)
          HomeFeaturedEventSection(onViewChurches: () => onNavigateToTab(1)),
        const HomeFeaturedNewsSection(),
      ],
    );
  }
}
