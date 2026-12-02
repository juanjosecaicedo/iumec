import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_assignment.dart';
import '../../../../domain/entities/worship_plan_assignment.dart';
import '../../../../domain/entities/worship_plan_detail.dart';
import '../../../../domain/usecases/respond_worship_assignment_usecase.dart';
import '../../../providers/member_session_provider.dart';
import '../../../providers/worship_agenda_provider.dart';
import '../../../providers/worship_plan_provider.dart';
import 'plan_respond_action.dart';
import 'plan_maybe_read.dart';

/// Inline accept/decline bar when the signed-in member has a pending invite.
class PlanRespondBar extends StatefulWidget {
  final WorshipPlanDetail plan;
  const PlanRespondBar({super.key, required this.plan});

  @override
  State<PlanRespondBar> createState() => _PlanRespondBarState();
}

class _PlanRespondBarState extends State<PlanRespondBar> {
  bool _busy = false;

  Future<void> _respond(WorshipPlanAssignment a, bool accept) async {
    if (_busy) return;
    setState(() => _busy = true);
    final item = WorshipAssignment(
      id: a.id,
      planId: widget.plan.id,
      planTitle: widget.plan.title,
      planStartsAt: widget.plan.startsAt,
      positionName: a.positionName,
      leadsWorship: a.leadsWorship,
      status: WorshipAssignmentStatus.pending,
      songsCount: widget.plan.setlist.where((s) => s.isSong).length,
    );
    final ok = await respondFromPlanDetail(context, item, accept: accept);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      context.read<WorshipPlanProvider>().load(widget.plan.id, refresh: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final memberId = maybeProvide<MemberSessionProvider>(
      context,
      listen: true,
    )?.profile?.id;
    final pending = memberId == null
        ? null
        : widget.plan.assignments
              .where((a) => a.memberId == memberId && a.isPending)
              .firstOrNull;
    final canRespond =
        maybeProvide<WorshipAgendaProvider>(context) != null ||
        sl.isRegistered<WorshipAgendaProvider>() ||
        sl.isRegistered<RespondWorshipAssignmentUseCase>();
    if (pending == null || !canRespond) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _busy ? null : () => _respond(pending, false),
              child: Text(context.tr('Rechazar')),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FilledButton(
              onPressed: _busy ? null : () => _respond(pending, true),
              child: Text(context.tr('Confirmar')),
            ),
          ),
        ],
      ),
    );
  }
}
