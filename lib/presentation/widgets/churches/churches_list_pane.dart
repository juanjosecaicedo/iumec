import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/church_selector_provider.dart';
import '../../providers/churches_directory_provider.dart';
import 'church_nearest_card.dart';
import 'churches_empty_state.dart';
import 'churches_error_state.dart';
import 'churches_filter_chips.dart';
import 'churches_load_more_indicator.dart';
import 'churches_search_header.dart';
import 'churches_section_title.dart';
import 'churches_sliver_list.dart';

/// The scrolling list of churches: header, filters, the nearest church
/// (once the location is known) and the rest.
class ChurchesListPane extends StatelessWidget {
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final Future<void> Function() onRefresh;
  final bool showViewToggle;

  const ChurchesListPane({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
    required this.onRefresh,
    required this.showViewToggle,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChurchSelectorProvider>();
    final directory = context.watch<ChurchesDirectoryProvider>();
    final entries = directory.entriesFor(provider.churches);
    final nearest = directory.userPoint != null && entries.isNotEmpty && entries.first.distanceKm != null
        ? entries.first
        : null;
    final rest = nearest == null ? entries : entries.skip(1).toList();
    final margin = LuminaFaithDesignSystem.getPageMargin(context);

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: ChurchesSearchHeader(
              searchController: searchController,
              onSearchChanged: onSearchChanged,
              showViewToggle: showViewToggle,
            ),
          ),
          const SliverToBoxAdapter(child: ChurchesFilterChips()),
          if (provider.isLoading)
            const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
          else if (provider.error != null && provider.churches.isEmpty)
            SliverFillRemaining(
              child: ChurchesErrorState(message: provider.error!, onRetry: provider.retry),
            )
          else if (entries.isEmpty)
            SliverFillRemaining(
              child: ChurchesEmptyState(hasQuery: searchController.text.isNotEmpty),
            )
          else ...[
            if (nearest != null) ...[
              ChurchesSectionTitle(text: context.tr('Más cercana a ti'), margin: margin),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: margin),
                sliver: SliverToBoxAdapter(child: ChurchNearestCard(entry: nearest)),
              ),
            ],
            if (rest.isNotEmpty) ...[
              ChurchesSectionTitle(
                text: nearest != null ? context.tr('Todas las sedes') : null,
                margin: margin,
              ),
              ChurchesSliverList(entries: rest, margin: margin),
            ],
            SliverToBoxAdapter(
              child: ChurchesLoadMoreIndicator(
                isLoadingMore: provider.isLoadingMore,
                error: provider.error,
                hasMore: provider.hasMore,
                onRetry: provider.retry,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: LuminaFaithDesignSystem.spaceLg)),
          ],
        ],
      ),
    );
  }
}
