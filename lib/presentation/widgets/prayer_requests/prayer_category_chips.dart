import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/prayer_wall_settings.dart';

/// "All", one chip per category of the church and "Answered".
class PrayerCategoryChips extends StatelessWidget {
  final List<PrayerCategory> categories;
  final String? selectedCategory;
  final String? selectedStatus;
  final void Function({String? status, String? category}) onSelected;

  const PrayerCategoryChips({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.selectedStatus,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final options = <(String, String?, String?)>[
      (context.tr('Todas'), null, null),
      for (final c in categories) (c.label, null, c.value),
      (context.tr('Respondidas'), 'answered', null),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Row(
        children: [
          for (final (label, status, category) in options) ...[
            ChoiceChip(
              label: Text(label),
              selected: selectedStatus == status && selectedCategory == category,
              onSelected: (_) => onSelected(status: status, category: category),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
