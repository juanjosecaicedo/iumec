import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/prayer_request.dart';
import '../prayer_card_tags.dart';
import '../prayer_church_label.dart';

/// The request to pray for, in large type.
class PrayNowRequestView extends StatelessWidget {
  final PrayerRequest request;
  const PrayNowRequestView({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final author = request.isAnonymous
        ? context.tr('Petición anónima')
        : (request.authorName ?? context.tr('Miembro de la iglesia'));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PrayerCardTags(request: request),
        const SizedBox(height: 14),
        Text(
          request.title,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Text(request.description, style: const TextStyle(fontSize: 17, height: 1.6)),
        if (request.latestUpdateBody != null) ...[
          const SizedBox(height: 12),
          Text(
            '${context.tr('Actualización')}: “${request.latestUpdateBody}”',
            style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          '$author · ${request.prayersCount} ${context.tr('personas orando')}',
          style: TextStyle(fontSize: 14, color: cs.onSurfaceVariant),
        ),
        PrayerChurchLabel(request: request),
      ],
    );
  }
}
