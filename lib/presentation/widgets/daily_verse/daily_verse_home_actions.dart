import 'dart:async';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/daily_verse.dart';
import '../../../domain/entities/daily_verse_engagement.dart';
import '../../providers/daily_verse_engagement_provider.dart';
import '../../providers/daily_verse_provider.dart';
import '../../providers/member_session_provider.dart';
import '../news/news_action_button.dart';
import 'daily_verse_share.dart';
import 'engagement/comments_sheet.dart';
import 'engagement/story_engagement_factory.dart';

/// Like, comment and share today's verse without opening its story.
class DailyVerseHomeActions extends StatefulWidget {
  final DailyVerseToday today;
  const DailyVerseHomeActions({super.key, required this.today});

  @override
  State<DailyVerseHomeActions> createState() => _DailyVerseHomeActionsState();
}

class _DailyVerseHomeActionsState extends State<DailyVerseHomeActions> {
  /// Runs [action] as whoever is identified now, and hands the new totals to
  /// the home and its stored copy.
  Future<void> _with(Future<void> Function(DailyVerseEngagementProvider engagement) action) async {
    final verses = context.read<DailyVerseProvider>();
    final member = context.read<MemberSessionProvider>().profile;
    final engagement = await createStoryEngagement(
      today: widget.today,
      dailyVerseProvider: verses,
      memberId: member?.id,
      documentNumber: member?.documentNumber,
      refreshNow: false,
    );
    if (engagement == null) return;
    void publish() => verses.applyEngagement(engagement.summary);
    engagement.addListener(publish);
    try {
      if (mounted) await action(engagement);
    } finally {
      engagement.removeListener(publish);
      engagement.dispose();
    }
  }

  Future<void> _like(DailyVerseEngagementProvider engagement) async {
    final messenger = ScaffoldMessenger.of(context);
    final locked = context.tr('Identifícate como miembro para reaccionar.');
    // Another reaction given in the story counts too: the heart takes it back.
    final error = engagement.canReact
        ? await engagement.react(engagement.summary.myReaction ?? dailyVerseReactionTypes.first)
        : locked;
    if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
  }

  Future<void> _share(BuildContext button) {
    final verses = context.read<DailyVerseProvider>();
    final verse = widget.today.verse!;
    return shareDailyVerse(button, verse, onShared: () => unawaited(verses.countShare(verse)));
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.today.engagement ?? const DailyVerseEngagementSummary();
    final config = widget.today.appConfig.engagement;
    final liked = summary.myReaction != null;
    return Transform.translate(
      // The icons line up with the text above, not their touch area.
      offset: const Offset(-9, 0),
      child: Wrap(
        children: [
          if (config.reactionsEnabled || summary.reactionsTotal > 0)
            NewsActionButton(
              icon: liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              count: summary.reactionsTotal,
              rolling: true,
              tooltip: context.tr('Me gusta'),
              active: liked,
              onPressed: () => _with(_like),
            ),
          if (config.commentsEnabled || summary.commentsCount > 0)
            NewsActionButton(
              icon: LucideIcons.messageCircle,
              count: summary.commentsCount,
              rolling: true,
              tooltip: context.tr('Comentarios'),
              onPressed: () => _with((engagement) => showDailyVerseComments(context, engagement)),
            ),
          Builder(
            builder: (context) => NewsActionButton(
              icon: LucideIcons.share,
              count: summary.sharesCount,
              rolling: true,
              tooltip: context.tr('Compartir'),
              onPressed: () => _share(context),
            ),
          ),
        ],
      ),
    );
  }
}
