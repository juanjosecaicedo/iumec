import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_assignment.dart';
import '../../../providers/worship_agenda_provider.dart';
import '../../../screens/worship/worship_plan_detail_screen.dart';
import '../common/worship_section_label.dart';
import 'agenda_actions.dart';
import 'agenda_filter_chips.dart';
import 'agenda_invitation_card.dart';
import 'agenda_service_row.dart';

/// Filters, the highlighted invitation and the list of services.
class AgendaList extends StatelessWidget {
  const AgendaList({super.key});

  Future<void> _open(BuildContext context, WorshipAssignment a) async {
    final agenda = context.read<WorshipAgendaProvider>();
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorshipPlanDetailScreen(planId: a.planId),
      ),
    );
    if (context.mounted) agenda.load();
  }

  Widget _card(BuildContext context, WorshipAssignment a, bool busy) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: AgendaInvitationCard(
      assignment: a,
      busy: busy,
      onOpen: () => _open(context, a),
      onDecline: () => respondToAssignment(context, a, accept: false),
      onAccept: () => respondToAssignment(context, a, accept: true),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WorshipAgendaProvider>();
    final upcoming = p.filter == WorshipAgendaFilter.upcoming;
    final cards = p.filter == WorshipAgendaFilter.pending;
    final featured = upcoming ? p.featured : null;
    final empty = p.visible.isEmpty && featured == null;
    return RefreshIndicator(
      onRefresh: p.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          AgendaFilterChips(
            selected: p.filter,
            pendingCount: p.pending.length,
            onChanged: p.setFilter,
          ),
          const SizedBox(height: 16),
          if (featured != null) _card(context, featured, p.responding),
          if (empty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Center(child: Text(context.tr(_emptyText(p.filter)))),
            )
          else if (p.visible.isNotEmpty && upcoming)
            const WorshipSectionLabel(
              'Próximos servicios',
              padding: EdgeInsets.only(bottom: 4),
            ),
          for (final a in p.visible)
            cards
                ? _card(context, a, p.responding)
                : AgendaServiceRow(
                    assignment: a,
                    onTap: () => _open(context, a),
                  ),
        ],
      ),
    );
  }

  String _emptyText(WorshipAgendaFilter f) => switch (f) {
    WorshipAgendaFilter.upcoming => 'No tienes servicios próximos',
    WorshipAgendaFilter.pending => 'No tienes invitaciones pendientes',
    WorshipAgendaFilter.past => 'Aún no tienes servicios pasados',
  };
}
