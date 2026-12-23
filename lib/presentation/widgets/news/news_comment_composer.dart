import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/news_comments_provider.dart';
import '../course_discussion/comment_reply_banner.dart';
import '../daily_challenge/adaptive/challenge_breakpoints.dart';

/// Box to comment or reply, at the bottom of the detail.
class NewsCommentComposer extends StatefulWidget {
  final VoidCallback onSent;
  const NewsCommentComposer({super.key, required this.onSent});

  @override
  State<NewsCommentComposer> createState() => _NewsCommentComposerState();
}

class _NewsCommentComposerState extends State<NewsCommentComposer> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send(NewsCommentsProvider p) async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    final error = await p.send(text);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    if (!mounted) return;
    _controller.clear();
    FocusScope.of(context).unfocus();
    widget.onSent();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<NewsCommentsProvider>();
    if (!p.loaded || !p.enabled) return const SizedBox.shrink();
    final replying = p.replyTo;

    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        child: ChallengeReadable(
          maxWidth: 640,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (replying != null)
                CommentReplyBanner(name: replying.author.name, onCancel: () => p.setReplyTo(null)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 5,
                      maxLength: 2000,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(hintText: context.tr('Escribe un comentario'), counterText: ''),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: context.tr('Enviar'),
                    onPressed: p.sending ? null : () => _send(p),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
