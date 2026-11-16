import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/prayer_request.dart';
import 'prayer_empty_error_view.dart';
import 'prayer_request_card.dart';

class PrayerPaginatedList extends StatelessWidget {
  final bool loading;
  final String? error;
  final List<PrayerRequest> items;
  final bool hasMore;
  final ScrollController scrollController;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptySubtitle;
  final bool isMineTab;
  final bool Function(int id) isTogglingPray;
  final void Function(PrayerRequest item) onTogglePray;
  final void Function(PrayerRequest item)? onMarkAnswered;

  const PrayerPaginatedList({
    super.key,
    required this.loading,
    required this.error,
    required this.items,
    required this.hasMore,
    required this.scrollController,
    required this.onRefresh,
    required this.onRetry,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptySubtitle,
    this.isMineTab = false,
    required this.isTogglingPray,
    required this.onTogglePray,
    this.onMarkAnswered,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error != null) {
      return PrayerEmptyOrErrorView(
        icon: Icons.error_outline,
        title: context.tr('No se pudo cargar'),
        subtitle: error!,
        actionLabel: 'Reintentar',
        onAction: onRetry,
      );
    }
    if (items.isEmpty) {
      return PrayerEmptyOrErrorView(
        icon: emptyIcon,
        title: emptyTitle,
        subtitle: emptySubtitle,
      );
    }
    return RefreshIndicator(
      color: LuminaFaithDesignSystem.primary,
      onRefresh: onRefresh,
      child: ListView.builder(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        itemCount: items.length + (hasMore ? 1 : 0),
        itemBuilder: (context, idx) {
          if (idx >= items.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final item = items[idx];
          return PrayerRequestCard(
            request: item,
            isMineTab: isMineTab,
            isTogglingPray: isTogglingPray(item.id),
            onTogglePray: () => onTogglePray(item),
            onMarkAnswered:
                onMarkAnswered != null ? () => onMarkAnswered!(item) : null,
          );
        },
      ),
    );
  }
}
