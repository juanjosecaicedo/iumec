import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../prayer_requests/prayer_empty_error_view.dart';

/// Loading, error and empty states of an organizer list, with pull to refresh.
class WorshipOrganizeBody extends StatelessWidget {
  final bool loading;
  final String? error;
  final bool isEmpty;
  final bool showEmptyView;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptySubtitle;
  final Future<void> Function() onRefresh;
  final Widget child;

  const WorshipOrganizeBody({
    super.key,
    required this.loading,
    required this.error,
    required this.isEmpty,
    this.showEmptyView = true,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.onRefresh,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (loading && isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null && isEmpty) {
      return PrayerEmptyOrErrorView(
        icon: Icons.error_outline,
        title: context.tr('No se pudo cargar'),
        subtitle: context.tr(error!),
        actionLabel: 'Reintentar',
        onAction: onRefresh,
      );
    }
    if (isEmpty && showEmptyView) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: LayoutBuilder(
          builder: (_, box) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: box.maxHeight,
              child: PrayerEmptyOrErrorView(
                icon: emptyIcon,
                title: context.tr(emptyTitle),
                subtitle: context.tr(emptySubtitle),
              ),
            ),
          ),
        ),
      );
    }
    return RefreshIndicator(onRefresh: onRefresh, child: child);
  }
}
