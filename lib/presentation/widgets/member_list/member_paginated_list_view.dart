import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import 'member_list_error_view.dart';

class MemberPaginatedListView<T> extends StatelessWidget {
  final bool loading;
  final String? error;
  final List<T> items;
  final bool isEmpty;
  final bool hasMore;
  final ScrollController scrollController;
  final Future<void> Function() onRefresh;
  final Widget emptyView;
  final Widget Function(BuildContext context, T item) itemBuilder;

  const MemberPaginatedListView({
    super.key,
    required this.loading,
    required this.error,
    required this.items,
    required this.isEmpty,
    required this.hasMore,
    required this.scrollController,
    required this.onRefresh,
    required this.emptyView,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error != null && items.isEmpty) {
      return MemberListErrorView(error: error!, onRetry: onRefresh);
    }
    if (isEmpty) return emptyView;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        controller: scrollController,
        padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
        itemCount: items.length + (hasMore ? 1 : 0),
        itemBuilder: (ctx, i) {
          if (i >= items.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return itemBuilder(ctx, items[i]);
        },
      ),
    );
  }
}
