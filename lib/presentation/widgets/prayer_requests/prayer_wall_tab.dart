import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/prayer_requests_provider.dart';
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
      if (_scrollCtrl.position.pixels >=
          _scrollCtrl.position.maxScrollExtent - 200) {
        context.read<PrayerRequestsProvider>().loadMoreWall(widget.memberId);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PrayerRequestsProvider>().loadWall(widget.memberId);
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
    final filters = [
      (null, context.tr('Todas')),
      ('active', context.tr('Activas')),
      ('answered', context.tr('Respondidas')),
    ];

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              for (final f in filters) ...[
                ChoiceChip(
                  label: Text(f.$2),
                  selected: p.statusFilter == f.$1,
                  onSelected: (_) => p.loadWall(widget.memberId, status: f.$1),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        Expanded(
          child: PrayerPaginatedList(
            loading: p.wallLoading,
            error: p.wallError,
            items: p.wallItems,
            hasMore: p.wallHasMore,
            scrollController: _scrollCtrl,
            onRefresh: () => p.loadWall(widget.memberId, status: p.statusFilter),
            onRetry: () => p.loadWall(widget.memberId, status: p.statusFilter),
            emptyIcon: Icons.volunteer_activism_outlined,
            emptyTitle: context.tr('Aún no hay peticiones'),
            emptySubtitle:
                context.tr('Sé el primero en compartir una petición de oración.'),
            isTogglingPray: p.isToggling,
            onTogglePray: (item) =>
                p.togglePray(id: item.id, memberId: widget.memberId),
          ),
        ),
      ],
    );
  }
}
