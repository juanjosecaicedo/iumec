import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_ability.dart';
import '../../../../domain/entities/worship_plan_detail.dart';
import '../../../providers/worship_access_provider.dart';
import '../../../providers/worship_plan_provider.dart';
import '../organize/worship_schedule_nav.dart';
import 'plan_confirm_dialog.dart';
import 'plan_maybe_read.dart';

enum _PlanAction { schedule, publish, delete }

/// The ⋮ of the app bar, only for who may schedule: people, publish, delete.
class PlanMenuButton extends StatelessWidget {
  final WorshipPlanDetail plan;
  const PlanMenuButton({super.key, required this.plan});

  Future<void> _run(BuildContext context, _PlanAction action) async {
    final provider = context.read<WorshipPlanProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    String? failure;
    switch (action) {
      case _PlanAction.schedule:
        await openWorshipScheduleEditor(context, plan.id);
        return provider.load(plan.id, refresh: true);
      case _PlanAction.publish:
        if (!await confirmPlanAction(
          context,
          title: '¿Publicar esta programación?',
          message: 'Las personas programadas serán notificadas.',
          action: 'Publicar plan',
        )) {
          return;
        }
        await provider.publish(plan.id);
        failure = provider.actionError;
      case _PlanAction.delete:
        if (!context.mounted ||
            !await confirmPlanAction(
              context,
              title: '¿Eliminar esta programación?',
              message:
                  'Se borrará junto con su setlist. Esta acción no se puede deshacer.',
              action: 'Eliminar',
              destructive: true,
            )) {
          return;
        }
        if (await provider.delete(plan.id)) return nav.pop();
        failure = provider.actionError;
    }
    if (failure != null && context.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(context.tr(failure))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final access =
        maybeProvide<WorshipAccessProvider>(context, listen: true) ??
        (sl.isRegistered<WorshipAccessProvider>()
            ? sl<WorshipAccessProvider>()
            : null);
    if (access == null || !access.can(WorshipAbility.schedule)) {
      return const SizedBox.shrink();
    }
    final cs = Theme.of(context).colorScheme;
    return PopupMenuButton<_PlanAction>(
      tooltip: context.tr('Más opciones'),
      onSelected: (a) => _run(context, a),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _PlanAction.schedule,
          child: Text(context.tr('Programar personas')),
        ),
        if (!plan.isPublished)
          PopupMenuItem(
            value: _PlanAction.publish,
            child: Text(context.tr('Publicar plan')),
          ),
        PopupMenuItem(
          value: _PlanAction.delete,
          child: Text(
            context.tr('Eliminar'),
            style: TextStyle(color: cs.error),
          ),
        ),
      ],
    );
  }
}
