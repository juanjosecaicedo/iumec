import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/worship_reminder_rule.dart';
import '../../providers/worship_reminder_rules_provider.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../../widgets/worship/organize/worship_confirm_dialog.dart';
import '../../widgets/worship/organize/worship_organize_body.dart';
import '../../widgets/worship/templates/worship_reminder_rule_sheet.dart';
import '../../widgets/worship/templates/worship_reminder_rule_tile.dart';

/// The rules that remind people of their services.
class WorshipReminderRulesScreen extends StatefulWidget {
  const WorshipReminderRulesScreen({super.key});

  @override
  State<WorshipReminderRulesScreen> createState() => _State();
}

class _State extends State<WorshipReminderRulesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<WorshipReminderRulesProvider>().load();
    });
  }

  Future<void> _edit([WorshipReminderRule? rule]) {
    final p = context.read<WorshipReminderRulesProvider>();
    return showWorshipReminderRuleSheet(
      context,
      rule: rule,
      templates: p.templates,
      onSave: (r) async => await p.save(r) ? null : p.actionError,
    );
  }

  Future<void> _delete(WorshipReminderRule rule) async {
    final p = context.read<WorshipReminderRulesProvider>();
    final ok = await showWorshipConfirm(
      context,
      title: 'Eliminar regla',
      message: 'Ya no se enviará este recordatorio.',
      confirmLabel: 'Eliminar',
      destructive: true,
    );
    if (!ok) return;
    await p.remove(rule);
    if (mounted) showWorshipMessage(context, p.actionError);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WorshipReminderRulesProvider>();
    return WorshipScaffold(
      appBar: AppBar(title: Text(context.tr('Recordatorios'))),
      body: WorshipOrganizeBody(
        loading: p.loading,
        error: p.error,
        isEmpty: p.rules.isEmpty,
        emptyIcon: Icons.notifications_none,
        emptyTitle: 'Aún no hay reglas',
        emptySubtitle: 'Crea una para recordar a quienes sirven.',
        onRefresh: p.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            for (final r in p.rules)
              WorshipReminderRuleTile(
                rule: r,
                templateName: p.templateName(r.templateId),
                onEdit: () => _edit(r),
                onDelete: p.busy ? null : () => _delete(r),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: p.busy ? null : _edit,
              icon: const Icon(Icons.add),
              label: Text(context.tr('Nueva regla')),
            ),
          ),
        ),
      ),
    );
  }
}
