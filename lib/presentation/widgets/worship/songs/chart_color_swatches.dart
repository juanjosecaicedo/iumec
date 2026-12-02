import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';

const _labels = {
  'green': 'Verde',
  'blue': 'Azul',
  'ink': 'Negro',
  'amber': 'Ámbar',
  'purple': 'Morado',
  'gray': 'Gris',
};

/// One circle per color of the chart palette; the chosen one has a ring.
class ChartColorSwatches extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;

  const ChartColorSwatches({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 10,
      children: [
        for (final name in LuminaFaithDesignSystem.chartPalette)
          Semantics(
            button: true,
            selected: name == selected,
            label: context.tr(_labels[name] ?? name),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => onSelected(name),
              child: Container(
                width: 44,
                height: 44,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    width: 2,
                    color: name == selected ? cs.onSurface : cs.outlineVariant,
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: LuminaFaithDesignSystem.chartColor(context, name),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
