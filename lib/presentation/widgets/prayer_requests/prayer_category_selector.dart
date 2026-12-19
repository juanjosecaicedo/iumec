import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/prayer_wall_settings.dart';

/// Single choice of the request's category.
class PrayerCategorySelector extends StatelessWidget {
  final List<PrayerCategory> categories;
  final String value;
  final ValueChanged<String> onChanged;

  const PrayerCategorySelector({super.key, required this.categories, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final options = categories.isEmpty ? [PrayerCategory(value: 'other', label: context.tr('Otra'))] : categories;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('Categoría'),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in options)
              ChoiceChip(label: Text(c.label), selected: value == c.value, onSelected: (_) => onChanged(c.value)),
          ],
        ),
      ],
    );
  }
}
