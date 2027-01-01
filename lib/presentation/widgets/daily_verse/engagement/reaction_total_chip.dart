import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_verse_engagement.dart';
import '../../rolling_counter/rolling_counter.dart';
import 'reaction_emoji.dart';
import 'story_glass_surface.dart';

/// Glass chip with the most used reactions and the total. Opens the
/// comments sheet, which lists every reaction with its count.
class ReactionTotalChip extends StatelessWidget {
  final DailyVerseEngagementSummary summary;
  final VoidCallback onTap;

  const ReactionTotalChip({
    super.key,
    required this.summary,
    required this.onTap,
  });

  List<String> _shown() {
    final used = dailyVerseReactionTypes.where((t) => summary.count(t) > 0).toList()
      ..sort((a, b) => summary.count(b).compareTo(summary.count(a)));
    final mine = summary.myReaction;
    return {if (mine != null) mine, ...used}.take(2).toList();
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown();
    return Semantics(
      button: true,
      label: '${context.tr('Reacciones')} ${summary.reactionsTotal}',
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 30,
        child: SizedBox(
          height: 46,
          child: Center(
            child: StoryGlassSurface(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (shown.isEmpty)
                    const Icon(LucideIcons.heart, color: Colors.white, size: 18)
                  else
                    for (final type in shown) ReactionEmoji(type: type, size: 15),
                  const SizedBox(width: 5),
                  RollingCounter(
                    value: summary.reactionsTotal,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
