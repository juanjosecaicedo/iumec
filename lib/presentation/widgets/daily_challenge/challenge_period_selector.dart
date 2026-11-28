import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// Week / month / all-time switch for the ranking.
class ChallengePeriodSelector extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const ChallengePeriodSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<String>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(value: 'week', label: Text(context.tr('Semana'))),
        ButtonSegment(value: 'month', label: Text(context.tr('Mes'))),
        ButtonSegment(value: 'all', label: Text(context.tr('Histórico'))),
      ],
      selected: {value},
      onSelectionChanged: (selection) => onChanged(selection.first),
      style: const ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size.fromHeight(44)),
      ),
    );
  }
}
