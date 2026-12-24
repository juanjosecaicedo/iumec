import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../providers/news_provider.dart';
import 'news_labels.dart';

class NewsFilterChips extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;

  const NewsFilterChips({super.key, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          for (final key in NewsProvider.filters)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(NewsLabels.filter(context, key)),
                labelStyle: LuminaFaithDesignSystem.interText(
                  14,
                  weight: FontWeight.w600,
                  height: 20 / 14,
                  color: selected == key ? cs.primary : cs.onSurface,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.standard,
                selected: selected == key,
                onSelected: (_) => onSelected(key),
              ),
            ),
        ],
      ),
    );
  }
}
