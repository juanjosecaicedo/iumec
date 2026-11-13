import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../design_system.dart';
import '../../providers/volunteer_opportunities_provider.dart';
import '../volunteer_opportunity_card.dart';
import 'open_opportunity_detail.dart';
import 'volunteer_empty_state.dart';
import 'volunteer_error_state.dart';

import '../../../core/l10n/app_strings.dart';
class OpportunitiesTab extends StatefulWidget {
  final int Function() memberIdOf;
  const OpportunitiesTab({super.key, required this.memberIdOf});

  @override
  State<OpportunitiesTab> createState() => _OpportunitiesTabState();
}

class _OpportunitiesTabState extends State<OpportunitiesTab> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<VolunteerOpportunitiesProvider>().loadMore(
        widget.memberIdOf(),
      );
    }
  }

  Future<void> _refresh() => context
      .read<VolunteerOpportunitiesProvider>()
      .refresh(widget.memberIdOf());

  @override
  Widget build(BuildContext context) {
    final list = context.watch<VolunteerOpportunitiesProvider>();
    if (list.loading) return const Center(child: CircularProgressIndicator());
    if (list.error != null && list.items.isEmpty) {
      return VolunteerErrorState(message: list.error!, onRetry: _refresh);
    }
    if (list.isEmpty) {
      return VolunteerEmptyState(
        icon: LucideIcons.heartHandshake,
        title: context.tr('No hay oportunidades disponibles'),
        subtitle: context.tr('Vuelve a revisar más tarde.'),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
        itemCount: list.items.length + (list.hasMore ? 1 : 0),
        itemBuilder: (ctx, i) {
          if (i >= list.items.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final o = list.items[i];
          return VolunteerOpportunityCard(
            opportunity: o,
            onTap: () => openOpportunityDetail(
              context,
              opportunityId: o.id,
              memberId: widget.memberIdOf(),
            ),
          );
        },
      ),
    );
  }
}
