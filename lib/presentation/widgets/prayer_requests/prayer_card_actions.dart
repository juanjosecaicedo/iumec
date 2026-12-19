import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/prayer_request.dart';
import 'prayer_pray_button.dart';

/// "I'm praying", encouragement count and, on the author's own tab, "mark answered".
class PrayerCardActions extends StatelessWidget {
  final PrayerRequest request;
  final bool isMineTab;
  final bool isTogglingPray;
  final VoidCallback onTogglePray;
  final VoidCallback onOpen;
  final VoidCallback? onMarkAnswered;

  const PrayerCardActions({
    super.key,
    required this.request,
    required this.isMineTab,
    required this.isTogglingPray,
    required this.onTogglePray,
    required this.onOpen,
    this.onMarkAnswered,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        PrayerPrayButton(
          hasPrayed: request.hasPrayed,
          count: request.prayersCount,
          loading: isTogglingPray,
          onPressed: onTogglePray,
        ),
        OutlinedButton.icon(
          onPressed: onOpen,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            shape: const StadiumBorder(),
          ),
          icon: const Icon(Icons.chat_bubble_outline, size: 16),
          label: Text(
            '${context.tr('Ánimo')} · ${request.encouragementsCount}',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
        if (isMineTab && request.isActive && onMarkAnswered != null)
          TextButton.icon(
            onPressed: onMarkAnswered,
            icon: const Icon(Icons.check_circle_outline, size: 16),
            label: Text(context.tr('Marcar respondida'), style: const TextStyle(fontSize: 12)),
          ),
      ],
    );
  }
}
