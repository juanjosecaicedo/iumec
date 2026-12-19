import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/prayer_request.dart';
import 'prayer_tag.dart';

/// Category and urgency of a request.
class PrayerCardTags extends StatelessWidget {
  final PrayerRequest request;
  const PrayerCardTags({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final category = request.categoryLabel.isNotEmpty ? request.categoryLabel : context.tr('Otra');
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        PrayerTag(label: category),
        if (request.isUrgent)
          PrayerTag(label: context.tr('Urgente'), dotColor: Theme.of(context).colorScheme.error),
      ],
    );
  }
}
