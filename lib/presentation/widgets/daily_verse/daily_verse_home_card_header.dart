import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_verse.dart';

class DailyVerseHomeCardHeader extends StatelessWidget {
  final DailyVerseToday state;
  final DailyVerse verse;

  const DailyVerseHomeCardHeader({
    super.key,
    required this.state,
    required this.verse,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final duration = verse.videoDurationSeconds != null ? '${verse.videoDurationSeconds}s' : null;
    final badgeText = context.tr(state.isPlanB ? 'Versículo destacado' : 'Versículo del día');
    final pill = BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(999));

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: pill,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.bookOpen, size: 13, color: cs.onSurface),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    badgeText,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: cs.onSurface, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.2),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (verse.hasVideo) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: pill,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.play, size: 12, color: cs.onSurface),
                const SizedBox(width: 4),
                Text(
                  duration != null ? '${context.tr('Video')} $duration' : context.tr('Video'),
                  style: TextStyle(color: cs.onSurface, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
