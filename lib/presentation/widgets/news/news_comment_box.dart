import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/news_comment.dart';
import '../../providers/member_session_provider.dart';
import '../member_avatar/member_avatar_view.dart';
import 'news_comment_input.dart';
import 'news_quick_emojis.dart';
import 'news_reply_banner.dart';

/// How the composer looks: who is answered, the emojis, and the member's
/// picture next to the text field.
class NewsCommentBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focus;
  final NewsComment? replyingTo;
  final VoidCallback onCancelReply;
  final ValueChanged<String> onEmoji;
  final VoidCallback? onSend;

  const NewsCommentBox({
    super.key,
    required this.controller,
    required this.focus,
    required this.replyingTo,
    required this.onCancelReply,
    required this.onEmoji,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final me = sl<MemberSessionProvider>().profile;
    final answered = replyingTo;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (answered != null)
          NewsReplyBanner(
            name: answered.isMine ? context.tr('ti') : answered.author.name,
            onCancel: onCancelReply,
          ),
        const Divider(height: 1),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(14, 4, 14, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NewsQuickEmojis(onPick: onEmoji),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: MemberAvatarView(
                      name: me?.fullName ?? context.tr('Tú'),
                      url: me?.avatarUrl,
                      color: me?.avatarColor,
                      background: cs.surfaceContainer,
                      foreground: cs.onSurface,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: NewsCommentInput(
                      controller: controller,
                      focus: focus,
                      replying: answered != null,
                      onSend: onSend,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
