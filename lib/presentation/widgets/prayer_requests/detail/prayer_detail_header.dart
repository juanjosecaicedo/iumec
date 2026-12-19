import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/prayer_request.dart';
import '../prayer_card_header.dart';
import '../prayer_card_tags.dart';
import '../prayer_pray_button.dart';
import '../prayer_answered_banner.dart';

/// Author, tags, full text and "I'm praying" of the open request.
class PrayerDetailHeader extends StatelessWidget {
  final PrayerRequest request;
  final bool isTogglingPray;
  final VoidCallback onTogglePray;

  const PrayerDetailHeader({
    super.key,
    required this.request,
    required this.isTogglingPray,
    required this.onTogglePray,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PrayerCardHeader(request: request, isMineTab: request.isOwner),
        const SizedBox(height: 10),
        PrayerCardTags(request: request),
        const SizedBox(height: 10),
        Text(
          request.title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(request.description, style: TextStyle(fontSize: 15, height: 1.5, color: cs.onSurface)),
        if (request.isAnswered && (request.answeredNote?.isNotEmpty ?? false)) ...[
          const SizedBox(height: 12),
          PrayerAnsweredBanner(note: request.answeredNote!),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            PrayerPrayButton(
              hasPrayed: request.hasPrayed,
              count: request.prayersCount,
              loading: isTogglingPray,
              onPressed: onTogglePray,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                '${request.prayersCount} ${context.tr('personas orando')}',
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
