import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/daily_verse_formatters.dart';
import '../../../../domain/entities/daily_verse_engagement.dart';
import '../../../providers/daily_verse_engagement_provider.dart';

/// Reaction counters at the top of the comments sheet. Tapping one reacts
/// (when allowed); the viewer's own reaction uses the active green style.
class ReactionChips extends StatelessWidget {
  const ReactionChips({super.key});

  Future<void> _react(BuildContext context, DailyVerseEngagementProvider p, String type) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!p.canReact) {
      messenger.showSnackBar(SnackBar(content: Text(context.tr('Identifícate como miembro para reaccionar.'))));
      return;
    }
    final error = await p.react(type);
    if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
  }

  @override
  Widget build(BuildContext context) {
    final engagement = context.watch<DailyVerseEngagementProvider>();
    if (!engagement.config.reactionsEnabled) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final summary = engagement.summary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final type in dailyVerseReactionTypes)
            _chip(context, cs, type, summary.count(type), summary.myReaction == type,
                () => _react(context, engagement, type)),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, ColorScheme cs, String type, int count, bool mine, VoidCallback onTap) {
    return Semantics(
      button: true,
      selected: mine,
      label: '${context.tr(dailyVerseReactionLabel[type] ?? type)} $count',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: mine ? cs.primaryContainer : cs.surfaceContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(dailyVerseReactionEmoji[type] ?? '', style: const TextStyle(fontSize: 14)),
              const SizedBox(width: 4),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: mine ? cs.primary : cs.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
