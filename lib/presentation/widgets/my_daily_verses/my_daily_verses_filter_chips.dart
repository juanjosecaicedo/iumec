import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/my_daily_verses_provider.dart';

class MyDailyVersesFilterChips extends StatelessWidget {
  final MyDailyVersesFilter selected;
  final ValueChanged<MyDailyVersesFilter> onSelected;

  const MyDailyVersesFilterChips({super.key, required this.selected, required this.onSelected});

  static const _labels = {
    MyDailyVersesFilter.all: 'Todas',
    MyDailyVersesFilter.published: 'Publicadas',
    MyDailyVersesFilter.pending: 'Pendientes',
  };

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        for (final entry in _labels.entries)
          ChoiceChip(
            label: Text(context.tr(entry.value)),
            selected: selected == entry.key,
            showCheckmark: false,
            onSelected: (_) => onSelected(entry.key),
          ),
      ],
    );
  }
}
