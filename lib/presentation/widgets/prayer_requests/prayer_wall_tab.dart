import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/prayer_requests_provider.dart';
import '../../providers/prayer_wall_provider.dart';
import '../../screens/pray_now_screen.dart';
import 'pray_now_banner.dart';
import 'prayer_category_chips.dart';
import 'prayer_paginated_list.dart';

class PrayerWallTab extends StatefulWidget {
  final int memberId;
  const PrayerWallTab({super.key, required this.memberId});

  @override
  State<PrayerWallTab> createState() => _PrayerWallTabState();
}

class _PrayerWallTabState extends State<PrayerWallTab> {
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(() {
      if (_scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent - 200) {
        context.read<PrayerRequestsProvider>().loadMoreWall(widget.memberId);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PrayerRequestsProvider>().loadWall(widget.memberId);
      context.read<PrayerWallProvider>().load(widget.memberId);
    });
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _reload() {
    final p = context.read<PrayerRequestsProvider>();
    p.loadWall(widget.memberId, status: p.statusFilter, category: p.categoryFilter);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PrayerRequestsProvider>();
    final wall = context.watch<PrayerWallProvider>();

    return Column(
      children: [
        if (wall.waiting > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: PrayNowBanner(
              waiting: wall.waiting,
              urgent: wall.urgentWaiting,
              onStart: () => openPrayNow(context, widget.memberId),
            ),
          ),
        PrayerCategoryChips(
          categories: wall.settings.categories,
          selectedCategory: p.categoryFilter,
          selectedStatus: p.statusFilter,
          onSelected: ({status, category}) =>
              p.loadWall(widget.memberId, status: status, category: category),
        ),
        Expanded(
          child: PrayerPaginatedList(
            loading: p.wallLoading,
            error: p.wallError,
            items: p.wallItems,
            hasMore: p.wallHasMore,
            scrollController: _scrollCtrl,
            onRefresh: () async {
              _reload();
              await wall.refreshQueue(widget.memberId);
            },
            onRetry: _reload,
            emptyIcon: Icons.volunteer_activism_outlined,
            emptyTitle: context.tr('Aún no hay peticiones'),
            emptySubtitle: context.tr('Sé el primero en compartir una petición de oración.'),
            isTogglingPray: p.isToggling,
            onTogglePray: (item) => p.togglePray(id: item.id, memberId: widget.memberId),
          ),
        ),
      ],
    );
  }
}
