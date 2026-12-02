import 'package:material_ui/material_ui.dart';

/// Segmented control: gray track, the selected option in green. [options] maps
/// each value to its (already translated) label.
class WorshipSegmented extends StatelessWidget {
  final Map<String, String> options;
  final String selected;
  final ValueChanged<String> onChanged;
  final double height;

  const WorshipSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.height = 38,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: cs.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final e in options.entries)
            Expanded(
              child: Semantics(
                button: true,
                selected: e.key == selected,
                child: InkWell(
                  borderRadius: BorderRadius.circular(9),
                  onTap: () => onChanged(e.key),
                  child: Container(
                    height: height,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: e.key == selected ? cs.primaryContainer : null,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      e.value,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: e.key == selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: e.key == selected
                            ? cs.onPrimaryContainer
                            : cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
