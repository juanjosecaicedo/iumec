import 'package:material_ui/material_ui.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_reminder_rules_provider.dart';
import '../templates/worship_templates_nav.dart';
import 'worship_organize_row.dart';

/// The "Recordatorios" row of the organizer panel. It loads its own summary; a
/// failure leaves the subtitle empty instead of breaking the panel.
class WorshipRemindersRow extends StatefulWidget {
  /// Only tests pass one; the app resolves it.
  final WorshipReminderRulesProvider? provider;
  const WorshipRemindersRow({super.key, this.provider});

  @override
  State<WorshipRemindersRow> createState() => _State();
}

class _State extends State<WorshipRemindersRow> {
  late final WorshipReminderRulesProvider? _provider =
      widget.provider ??
      (sl.isRegistered<WorshipReminderRulesProvider>()
          ? sl<WorshipReminderRulesProvider>()
          : null);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _provider?.load();
    });
  }

  String _subtitle(BuildContext context) {
    final p = _provider;
    if (p == null || !p.loaded) return '';
    final n = p.rules.length;
    if (n == 0) return context.tr('Sin reglas');
    return '$n ${context.tr(n == 1 ? 'regla activa' : 'reglas activas')}';
  }

  @override
  Widget build(BuildContext context) {
    final p = _provider;
    if (p == null) {
      return WorshipOrganizeRow(
        icon: Icons.notifications_none,
        title: 'Recordatorios',
        subtitle: '',
        onTap: () {},
      );
    }
    return ListenableBuilder(
      listenable: p,
      builder: (_, _) => WorshipOrganizeRow(
        icon: Icons.notifications_none,
        title: 'Recordatorios',
        subtitle: _subtitle(context),
        onTap: () async {
          await openWorshipReminderRules(context, p);
          if (mounted) p.load();
        },
      ),
    );
  }
}
