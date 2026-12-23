import 'package:material_ui/material_ui.dart';
import '../../providers/news_provider.dart';
import 'news_labels.dart';

class NewsFilterChips extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;

  const NewsFilterChips({super.key, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          for (final key in NewsProvider.filters)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(NewsLabels.filter(context, key)),
                selected: selected == key,
                onSelected: (_) => onSelected(key),
              ),
            ),
        ],
      ),
    );
  }
}
