import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/prayer_requests_provider.dart';
import 'mark_answered_sheet.dart';
import 'prayer_paginated_list.dart';

class MyPrayerRequestsTab extends StatefulWidget {
  final int memberId;
  const MyPrayerRequestsTab({super.key, required this.memberId});

  @override
  State<MyPrayerRequestsTab> createState() => _MyPrayerRequestsTabState();
}

class _MyPrayerRequestsTabState extends State<MyPrayerRequestsTab> {
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(() {
      if (_scrollCtrl.position.pixels >=
          _scrollCtrl.position.maxScrollExtent - 200) {
        context.read<PrayerRequestsProvider>().loadMoreMine(widget.memberId);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PrayerRequestsProvider>().loadMine(widget.memberId);
    });
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PrayerRequestsProvider>();
    return PrayerPaginatedList(
      loading: p.myLoading,
      error: p.myError,
      items: p.myItems,
      hasMore: p.myHasMore,
      scrollController: _scrollCtrl,
      onRefresh: () => p.loadMine(widget.memberId),
      onRetry: () => p.loadMine(widget.memberId),
      emptyIcon: Icons.edit_note_outlined,
      emptyTitle: context.tr('Aún no tienes peticiones'),
      emptySubtitle:
          context.tr('Crea tu primera petición usando el botón Nueva Petición.'),
      isMineTab: true,
      isTogglingPray: p.isToggling,
      onTogglePray: (item) =>
          p.togglePray(id: item.id, memberId: widget.memberId),
      onMarkAnswered: (item) => markPrayerAnswered(context, item),
    );
  }
}
