import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/prayer_request.dart';
import '../../screens/prayer_request_detail_screen.dart';
import 'prayer_answered_banner.dart';
import 'prayer_card_actions.dart';
import 'prayer_card_header.dart';
import 'prayer_card_tags.dart';
import 'prayer_latest_update.dart';
import 'prayer_renewal_prompt.dart';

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
    final radius = BorderRadius.circular(LuminaFaithDesignSystem.radiusLg);
    void open() => openPrayerRequestDetail(context, request);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: cs.outlineVariant)),
      child: InkWell(
        borderRadius: radius,
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isMineTab && request.needsRenewal) ...[
                PrayerRenewalPrompt(request: request),
                const SizedBox(height: 12),
              ],
              PrayerCardHeader(request: request, isMineTab: isMineTab),
              const SizedBox(height: 8),
              PrayerCardTags(request: request),
              const SizedBox(height: 8),
              Text(
                request.title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                request.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13.5, color: cs.onSurface),
              ),
              if (request.latestUpdateBody != null && request.isActive) ...[
                const SizedBox(height: 10),
                PrayerLatestUpdate(body: request.latestUpdateBody!),
              ],
              if (request.isAnswered && (request.answeredNote?.isNotEmpty ?? false)) ...[
                const SizedBox(height: 10),
                PrayerAnsweredBanner(note: request.answeredNote!),
              ],
              const SizedBox(height: 12),
              PrayerCardActions(
                request: request,
                isMineTab: isMineTab,
                isTogglingPray: isTogglingPray,
                onTogglePray: onTogglePray,
                onOpen: open,
                onMarkAnswered: onMarkAnswered,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
