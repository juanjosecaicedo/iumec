import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../../domain/entities/prayer_request.dart';
import 'prayer_answered_banner.dart';
import 'prayer_card_header.dart';
import 'prayer_pray_button.dart';

class PrayerRequestCard extends StatelessWidget {
  final PrayerRequest request;
  final bool isMineTab;
  final bool isTogglingPray;
  final VoidCallback onTogglePray;
  final VoidCallback? onMarkAnswered;

  const PrayerRequestCard({
    super.key,
    required this.request,
    this.isMineTab = false,
    required this.isTogglingPray,
    required this.onTogglePray,
    this.onMarkAnswered,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PrayerCardHeader(request: request, isMineTab: isMineTab),
            const SizedBox(height: 8),
            Text(
              request.title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              request.description,
              style: TextStyle(fontSize: 13.5, color: cs.onSurface),
            ),
            if (request.isAnswered &&
                (request.answeredNote?.isNotEmpty ?? false)) ...[
              const SizedBox(height: 10),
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
                const Spacer(),
                if (isMineTab && request.isActive && onMarkAnswered != null)
                  TextButton.icon(
                    onPressed: onMarkAnswered,
                    icon: const Icon(Icons.check_circle_outline, size: 16),
                    label: Text(
                      context.tr('Marcar respondida'),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
