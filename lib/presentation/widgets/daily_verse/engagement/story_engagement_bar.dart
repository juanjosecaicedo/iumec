import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../providers/daily_verse_engagement_provider.dart';
import 'story_engagement_buttons.dart';
import 'story_reactions.dart';

/// Bottom of the daily verse story: the glass reaction tray and, under it,
/// the comment pill and counters. White content on a black scrim.
class StoryEngagementBar extends StatelessWidget {
  final VoidCallback onOpenComments;

  /// True while the viewer hovers or presses a reaction (pauses the story).
  final ValueChanged<bool> onInteractionChanged;

  const StoryEngagementBar({
    super.key,
    required this.onOpenComments,
    required this.onInteractionChanged,
  });

  /// Height the bar covers over the story, without the bottom safe area.
  static double heightFor({required bool reactions}) => reactions ? 156 : 82;

  @override
  Widget build(BuildContext context) {
    final engagement = context.watch<DailyVerseEngagementProvider>();
    final config = engagement.config;

    // Opaque so taps between the controls never change the story.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black.withValues(alpha: 0.6), Colors.transparent],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 24, 12, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (config.reactionsEnabled) ...[
                  StoryReactions(
                    engagement: engagement,
                    onActiveChanged: onInteractionChanged,
                  ),
                  const SizedBox(height: 14),
                ],
                StoryEngagementButtons(
                  summary: engagement.summary,
                  showComments: config.commentsEnabled,
                  showReactions: config.reactionsEnabled,
                  onOpenComments: onOpenComments,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
