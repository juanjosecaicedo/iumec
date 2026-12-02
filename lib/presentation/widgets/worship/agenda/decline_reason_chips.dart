import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import 'agenda_chip.dart';

const _reasons = ['Viaje', 'Salud', 'Trabajo', 'Familia', 'Otro'];

/// Single-choice reasons; tapping the chosen one clears it.
class DeclineReasonChips extends StatelessWidget {
  final String? selected;
  final ValueChanged<String?> onChanged;

  const DeclineReasonChips({super.key, this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    children: [
      for (final r in _reasons)
        AgendaChip(
          label: context.tr(r),
          selected: selected == r,
          onTap: () => onChanged(selected == r ? null : r),
        ),
    ],
  );
}
