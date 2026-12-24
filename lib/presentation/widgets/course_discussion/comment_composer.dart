import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/lesson_discussion_provider.dart';
import 'comment_reply_banner.dart';
import 'comment_type_selector.dart';
import 'discussion_labels.dart';

/// Bottom composer: the kind of post (or who is being answered) and the text.
class CommentComposer extends StatefulWidget {
  const CommentComposer({super.key});

  @override
  State<CommentComposer> createState() => _CommentComposerState();
}

class _CommentComposerState extends State<CommentComposer> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send(LessonDiscussionProvider p) async {
    final text = _controller.text.trim();
    if (text.length < 2) return;
    final messenger = ScaffoldMessenger.of(context);
    final error = await p.send(text);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    _controller.clear();
    if (mounted) FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<LessonDiscussionProvider>();
    final cs = Theme.of(context).colorScheme;
    final replying = p.replyTo;
    return Material(
      color: cs.surface,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (replying != null)
              CommentReplyBanner(name: replying.author.name, onCancel: () => p.setReplyTo(null))
            else
              CommentTypeSelector(value: p.composerType, onChanged: p.setComposerType),
            const SizedBox(height: 8),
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
                    decoration: InputDecoration(
                      hintText: DiscussionLabels.hint(context, p.composerType, replying != null),
                      counterText: '',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: context.tr('Publicar'),
                  onPressed: p.posting ? null : () => _send(p),
                  style: IconButton.styleFrom(backgroundColor: cs.primaryContainer, foregroundColor: cs.primary),
                  icon: p.posting
                      ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
