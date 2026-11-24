import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_verse_engagement.dart';
import '../../../daily_verse/identify_member_screen.dart';
import '../../../providers/daily_verse_comments_provider.dart';
import '../../../providers/daily_verse_engagement_provider.dart';
import '../../../providers/member_session_provider.dart';
import 'comment_composer.dart';
import 'comments_locked_footer.dart';

/// Composer when the viewer may comment; otherwise the "members only" notice.
class CommentsSheetFooter extends StatelessWidget {
  const CommentsSheetFooter({super.key});

  Future<void> _identify(BuildContext context) async {
    final engagement = context.read<DailyVerseEngagementProvider>();
    final comments = context.read<DailyVerseCommentsProvider>();
    final session = context.read<MemberSessionProvider>();
    final subtitle = context.tr('Ingresa tu número de documento para comentar y reaccionar.');
    final ok = await Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute(builder: (_) => IdentifyMemberScreen(subtitle: subtitle)),
    );
    final profile = session.profile;
    if (ok != true || profile == null) return;
    final viewer = DailyVerseViewer(memberId: profile.id, documentNumber: profile.documentNumber);
    engagement.updateViewer(viewer);
    comments.load(engagement.verseId, viewer);
  }

  @override
  Widget build(BuildContext context) {
    final engagement = context.watch<DailyVerseEngagementProvider>();
    if (!engagement.config.commentsEnabled) return const SizedBox.shrink();

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: engagement.canComment
            ? const CommentComposer()
            : CommentsLockedFooter(onIdentify: () => _identify(context)),
      ),
    );
  }
}
