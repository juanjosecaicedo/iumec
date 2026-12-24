import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../providers/news_comments_provider.dart';
import 'news_comment_input.dart';
import 'news_reply_banner.dart';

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
    final cs = Theme.of(context).colorScheme;
    final p = context.watch<NewsCommentsProvider>();
    if (!p.loaded || !p.enabled) return const SizedBox.shrink();
    final replying = p.replyTo;

    return Material(
      color: cs.surface,
      shape: Border(top: BorderSide(color: cs.outlineVariant)),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(12, 8, 12, 14),
        // As tall as its content: Center would take the whole screen.
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (replying != null)
                  NewsReplyBanner(name: replying.author.name, onCancel: () => p.setReplyTo(null)),
                NewsCommentInput(controller: _controller, onSend: p.sending ? null : () => _send(p)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
