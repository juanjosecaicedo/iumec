import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_agenda_provider.dart';

/// Bell of the AppBar: jumps to "Pendientes" and shows how many wait.
class AgendaBellButton extends StatelessWidget {
  const AgendaBellButton({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WorshipAgendaProvider>();
    final cs = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: context.tr('Ver invitaciones pendientes'),
      icon: Badge(
        isLabelVisible: p.pending.isNotEmpty,
        label: Text('${p.pending.length}'),
        backgroundColor: cs.onSurface,
        textColor: cs.surface,
        child: const Icon(Icons.notifications_none),
      ),
      onPressed: () => p.setFilter(WorshipAgendaFilter.pending),
    );
  }
}
