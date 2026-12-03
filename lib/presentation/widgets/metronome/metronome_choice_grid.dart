import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';

/// Rounded options in a grid; the selected one uses the active (green) colors.
class MetronomeChoiceGrid<T> extends StatelessWidget {
  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onSelected;
  final int columns;

  const MetronomeChoiceGrid({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
    this.columns = 4,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GridView.count(
      crossAxisCount: columns,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 2.2,
      children: [
        for (final v in values)
          Material(
            color: v == selected ? cs.primaryContainer : cs.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusXl),
              side: BorderSide(color: v == selected ? cs.primary : cs.outlineVariant),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => onSelected(v),
              child: Center(
                child: Text(
                  label(v),
                  style: TextStyle(
                    fontWeight: v == selected ? FontWeight.w600 : FontWeight.w400,
                    color: v == selected ? cs.primary : cs.onSurface,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
