import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_agenda_provider.dart';
import '../common/worship_badge.dart';
import 'agenda_chip.dart';

class AgendaFilterChips extends StatelessWidget {
  final WorshipAgendaFilter selected;
  final int pendingCount;
  final ValueChanged<WorshipAgendaFilter> onChanged;

  const AgendaFilterChips({
    super.key,
    required this.selected,
    required this.pendingCount,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    Widget chip(WorshipAgendaFilter f, String label, {Widget? trailing}) =>
        AgendaChip(
          label: context.tr(label),
          selected: selected == f,
          onTap: () => onChanged(f),
          trailing: trailing,
        );
    return Wrap(
      spacing: 8,
      children: [
        chip(WorshipAgendaFilter.upcoming, 'Próximos'),
        chip(
          WorshipAgendaFilter.pending,
          'Pendientes',
          trailing: pendingCount == 0
              ? null
              : WorshipBadge('$pendingCount', tone: WorshipTone.positive),
        ),
        chip(WorshipAgendaFilter.past, 'Pasados'),
      ],
    );
  }
}
