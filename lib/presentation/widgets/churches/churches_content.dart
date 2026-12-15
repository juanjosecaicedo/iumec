import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../domain/entities/church_directory_entry.dart';
import '../../providers/churches_directory_provider.dart';
import '../daily_challenge/adaptive/challenge_breakpoints.dart';
import 'churches_filter_chips.dart';
import 'churches_list_pane.dart';
import 'churches_map_pane.dart';
import 'churches_search_header.dart';

/// Lays out the churches tab: on phones and tablets in portrait the list or
/// the map (switched in the header); from tablets in landscape up, the list
/// beside the map.
class ChurchesContent extends StatelessWidget {
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final Future<void> Function() onRefresh;

  const ChurchesContent({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final view = context.select<ChurchesDirectoryProvider, ChurchesView>((p) => p.view);
    return LayoutBuilder(builder: (context, constraints) {
      final wide = ChallengeBreakpoints.isWide(constraints.maxWidth);
      ChurchesListPane list() => ChurchesListPane(
            searchController: searchController,
            onSearchChanged: onSearchChanged,
            onRefresh: onRefresh,
            showViewToggle: !wide,
          );

      if (wide) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: ChallengeBreakpoints.split),
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(width: 420, child: list()),
              VerticalDivider(width: 1, color: Theme.of(context).colorScheme.outlineVariant),
              const Expanded(child: ChurchesMapPane()),
            ]),
          ),
        );
      }

      if (view == ChurchesView.map) {
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ChurchesSearchHeader(
            searchController: searchController,
            onSearchChanged: onSearchChanged,
            showViewToggle: true,
          ),
          const ChurchesFilterChips(),
          const SizedBox(height: 8),
          const Expanded(child: ChurchesMapPane()),
        ]);
      }

      return ChallengeReadable(child: list());
    });
  }
}
