import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/daily_verse_formatters.dart';
import '../../../../domain/entities/daily_verse_engagement.dart';

/// Row with the comment entry pill, comment count and reaction button.
class StoryEngagementButtons extends StatelessWidget {
  final DailyVerseEngagementSummary summary;
  final bool showComments;
  final bool showReactions;
  final VoidCallback onOpenComments;
  final VoidCallback onHeartTap;

  const StoryEngagementButtons({
    super.key,
    required this.summary,
    required this.showComments,
    required this.showReactions,
    required this.onOpenComments,
    required this.onHeartTap,
  });

  @override
  Widget build(BuildContext context) {
    const white = Colors.white;
    final mine = summary.myReaction;
    return Row(
      children: [
        if (showComments) ...[
          Expanded(
            child: InkWell(
              onTap: onOpenComments,
              borderRadius: BorderRadius.circular(24),
              child: Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: white.withValues(alpha: 0.6)),
                ),
                child: Text(
                  context.tr('Escribe un comentario…'),
                  style: const TextStyle(color: white, fontSize: 14),
                ),
              ),
            ),
          ),
          _CountButton(
            icon: const Icon(LucideIcons.messageCircle, color: white, size: 22),
            count: summary.commentsCount,
            label: context.tr('Ver comentarios'),
            onTap: onOpenComments,
          ),
        ] else
          const Spacer(),
        if (showReactions)
          _CountButton(
            icon: mine != null
                ? Text(dailyVerseReactionEmoji[mine] ?? '', style: const TextStyle(fontSize: 22))
                : const Icon(LucideIcons.heart, color: white, size: 24),
            count: summary.reactionsTotal,
            label: context.tr('Reaccionar'),
            onTap: onHeartTap,
          ),
      ],
    );
  }
}

class _CountButton extends StatelessWidget {
  final Widget icon;
  final int count;
  final String label;
  final VoidCallback onTap;

  const _CountButton({required this.icon, required this.count, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkResponse(
        onTap: onTap,
        radius: 26,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(children: [
            icon,
            const SizedBox(width: 4),
            Text('$count', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }
}
