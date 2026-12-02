import 'package:material_ui/material_ui.dart';
import '../../agenda/agenda_chip.dart';

/// A titled group of pills; tapping the chosen one again clears it.
class SongFilterPills extends StatelessWidget {
  final String title;
  final List<String> options;
  final String? selected;
  final ValueChanged<String?> onSelected;

  const SongFilterPills({
    super.key,
    required this.title,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: [
              for (final o in options)
                AgendaChip(
                  label: o,
                  selected: o == selected,
                  onTap: () => onSelected(o == selected ? null : o),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
