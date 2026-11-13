import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../providers/church_selector_provider.dart';
import 'churches_empty_state.dart';
import 'churches_error_state.dart';
import 'churches_load_more_indicator.dart';
import 'churches_search_header.dart';
import 'churches_sliver_list.dart';

class ChurchesContent extends StatelessWidget {
  final ScrollController scrollController;
  final ChurchSelectorProvider provider;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  const ChurchesContent({
    super.key,
    required this.scrollController,
    required this.provider,
    required this.searchController,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    final double margin = LuminaFaithDesignSystem.getPageMargin(context);

    return CustomScrollView(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: ChurchesSearchHeader(
            totalChurches: provider.churches.length,
            searchController: searchController,
            onSearchChanged: onSearchChanged,
          ),
        ),
        if (provider.isLoading)
          const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          )
        else if (provider.error != null && provider.churches.isEmpty)
          SliverFillRemaining(
            child: ChurchesErrorState(
              message: provider.error!,
              onRetry: provider.retry,
            ),
          )
        else if (provider.churches.isEmpty)
          SliverFillRemaining(
            child: ChurchesEmptyState(
              hasQuery: searchController.text.isNotEmpty,
            ),
          )
        else ...[
          ChurchesSliverList(churches: provider.churches, margin: margin),
          SliverToBoxAdapter(
            child: ChurchesLoadMoreIndicator(
              isLoadingMore: provider.isLoadingMore,
              error: provider.error,
              hasMore: provider.hasMore,
              onRetry: provider.retry,
            ),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: LuminaFaithDesignSystem.spaceLg),
          ),
        ],
      ],
    );
  }
}
