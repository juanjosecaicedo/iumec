import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/small_groups_provider.dart';
import '../../screens/small_group_detail_screen.dart';
import '../prayer_requests/prayer_empty_error_view.dart';
import 'small_group_card.dart';

class SmallGroupsListTab extends StatefulWidget {
  final int memberId;
  final bool mine;
  const SmallGroupsListTab({
    super.key,
    required this.memberId,
    required this.mine,
  });

  @override
  State<SmallGroupsListTab> createState() => _SmallGroupsListTabState();
}

class _SmallGroupsListTabState extends State<SmallGroupsListTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<SmallGroupsProvider>();
      widget.mine ? p.loadMine(widget.memberId) : p.loadExplore(widget.memberId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<SmallGroupsProvider>();
    final loading = widget.mine ? p.myLoading : p.exploreLoading;
    final error = widget.mine ? p.myError : p.exploreError;
    final items = widget.mine ? p.myItems : p.exploreItems;
    Future<void> reload() =>
        widget.mine ? p.loadMine(widget.memberId) : p.loadExplore(widget.memberId);

    if (loading) return const Center(child: CircularProgressIndicator());
    if (error != null) {
      return PrayerEmptyOrErrorView(
        icon: Icons.error_outline,
        title: context.tr('No se pudo cargar'),
        subtitle: error,
        actionLabel: 'Reintentar',
        onAction: reload,
      );
    }
    if (items.isEmpty) {
      return PrayerEmptyOrErrorView(
        icon: Icons.groups_outlined,
        title: context.tr('No hay células disponibles'),
        subtitle: widget.mine
            ? context.tr('Aún no perteneces a ninguna célula.')
            : context.tr('Pronto publicaremos grupos pequeños en tu iglesia.'),
      );
    }
    return RefreshIndicator(
      color: LuminaFaithDesignSystem.primary,
      onRefresh: reload,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: items.length,
        itemBuilder: (ctx, idx) => SmallGroupCard(
          group: items[idx],
          onTap: () => Navigator.push(
            ctx,
            MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider.value(
                value: p,
                child: SmallGroupDetailScreen(
                  smallGroupId: items[idx].id,
                  memberId: widget.memberId,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
