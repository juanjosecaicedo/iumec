import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/reading_plans_provider.dart';
import '../../screens/reading_plan_detail_screen.dart';
import '../prayer_requests/prayer_empty_error_view.dart';
import 'reading_plan_card.dart';

class ReadingPlansListTab extends StatefulWidget {
  final int memberId;
  final bool mine;
  const ReadingPlansListTab({
    super.key,
    required this.memberId,
    required this.mine,
  });

  @override
  State<ReadingPlansListTab> createState() => _ReadingPlansListTabState();
}

class _ReadingPlansListTabState extends State<ReadingPlansListTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<ReadingPlansProvider>();
      widget.mine ? p.loadMine(widget.memberId) : p.loadExplore(widget.memberId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ReadingPlansProvider>();
    final loading = widget.mine ? p.mineLoading : p.exploreLoading;
    final error = widget.mine ? p.mineError : p.exploreError;
    final items = widget.mine ? p.mine : p.explore;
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
        icon: Icons.menu_book_outlined,
        title: context.tr('No hay planes disponibles'),
        subtitle: widget.mine
            ? context.tr('Aún no has iniciado ningún plan de lectura.')
            : context.tr('Pronto publicaremos nuevos planes devocionales.'),
      );
    }
    return RefreshIndicator(
      color: LuminaFaithDesignSystem.primary,
      onRefresh: reload,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: items.length,
        itemBuilder: (ctx, idx) => ReadingPlanCard(
          plan: items[idx],
          onTap: () => Navigator.push(
            ctx,
            MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider.value(
                value: p,
                child: ReadingPlanDetailScreen(
                  readingPlanId: items[idx].id,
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
