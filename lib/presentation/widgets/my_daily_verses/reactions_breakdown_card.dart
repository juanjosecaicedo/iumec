import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/daily_verse_formatters.dart';
import '../../../domain/entities/daily_verse_engagement.dart';
import '../../../domain/entities/my_daily_verse.dart';
import 'detail_section_card.dart';
import '../daily_verse/engagement/reaction_emoji.dart';

class ReactionsBreakdownCard extends StatelessWidget {
  final MyDailyVerseStats stats;
  final VoidCallback? onOpenComments;

  const ReactionsBreakdownCard({super.key, required this.stats, this.onOpenComments});

  @override
  Widget build(BuildContext context) {
    return DetailSectionCard(
      title: context.tr('Reacciones'),
      action: onOpenComments == null
          ? null
          : TextButton(onPressed: onOpenComments, child: Text(context.tr('Ver comentarios'))),
      children: [
        for (final type in dailyVerseReactionTypes)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(children: [
              SizedBox(
                width: 28,
                child: ReactionEmoji(type: type, size: 16),
              ),
              Expanded(child: Text(context.tr(dailyVerseReactionLabel[type] ?? type))),
              Text(
                '${stats.reactions[type] ?? 0}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ]),
          ),
      ],
    );
  }
}
