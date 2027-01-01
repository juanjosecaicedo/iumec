import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_verse_engagement.dart';
import '../../rolling_counter/count_pulse.dart';
import '../../rolling_counter/rolling_counter.dart';
import 'reaction_total_chip.dart';
import 'story_glass_surface.dart';

/// Row under the reaction tray: glass comment pill, comment count and the
/// reactions total. White content over the story's black scrim.
class StoryEngagementButtons extends StatelessWidget {
  final DailyVerseEngagementSummary summary;
  final bool showComments;
  final bool showReactions;
  final VoidCallback onOpenComments;

  const StoryEngagementButtons({
    super.key,
    required this.summary,
    required this.showComments,
    required this.showReactions,
    required this.onOpenComments,
  });

  @override
  Widget build(BuildContext context) {
    const white = Colors.white;
    final hint = context.tr('Escribe un comentario…');
    return Row(
      children: [
        if (showComments) ...[
          Expanded(
            child: Semantics(
              button: true,
              label: hint,
              excludeSemantics: true,
              child: InkWell(
                onTap: onOpenComments,
                borderRadius: BorderRadius.circular(999),
                child: StoryGlassSurface(
                  padding: const EdgeInsets.only(left: 18, right: 14),
                  child: SizedBox(
                    height: 46,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            hint,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: white.withValues(alpha: 0.85), fontSize: 14),
                          ),
                        ),
                        const Icon(LucideIcons.send, color: white, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          _CountButton(count: summary.commentsCount, label: context.tr('Ver comentarios'), onTap: onOpenComments),
        ] else
          const Spacer(),
        if (showReactions) ReactionTotalChip(summary: summary, onTap: onOpenComments),
      ],
    );
  }
}

class _CountButton extends StatelessWidget {
  final int count;
  final String label;
  final VoidCallback onTap;

  const _CountButton({required this.count, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: Row(children: [
            CountPulse(value: count, child: const Icon(LucideIcons.messageCircle, color: Colors.white, size: 21)),
            const SizedBox(width: 4),
            RollingCounter(value: count, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }
}
