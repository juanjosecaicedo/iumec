import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_groups.dart';

/// Which competition to see, for a member with more than one.
class CellPicker extends StatelessWidget {
  final List<ChallengeGroupCompetition> competitions;
  final int selected;
  final ValueChanged<int> onSelect;

  const CellPicker({super.key, required this.competitions, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Wrap(spacing: 8, runSpacing: 8, children: [
        for (final (i, k) in competitions.indexed)
          TextButton(
            onPressed: () => onSelect(i),
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: i == selected ? GamePalette.cell : c.soft,
              foregroundColor: i == selected ? Colors.white : c.ink,
              textStyle: GamePalette.text(14, weight: FontWeight.w700),
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 14),
            ),
            child: Text(k.name),
          ),
      ]),
    );
  }
}
