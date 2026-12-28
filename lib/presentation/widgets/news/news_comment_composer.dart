import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../domain/entities/news_comment.dart';
import '../../providers/news_comments_provider.dart';
import 'news_comment_box.dart';

/// Writes a comment or a reply, at the bottom of the comments.
class NewsCommentComposer extends StatefulWidget {
  final FocusNode? focus;
  final void Function({required bool isReply}) onSent;

  const NewsCommentComposer({super.key, this.focus, required this.onSent});

  @override
  State<NewsCommentComposer> createState() => _NewsCommentComposerState();
}

class _NewsCommentComposerState extends State<NewsCommentComposer> {
  final _controller = TextEditingController();
  final _ownFocus = FocusNode();
  late final NewsCommentsProvider _comments = context.read<NewsCommentsProvider>();
  NewsComment? _answered;

  FocusNode get _focus => widget.focus ?? _ownFocus;

  @override
  void initState() {
    super.initState();
    _comments.addListener(_focusOnReply);
  }

  /// "Responder" goes straight to writing.
  void _focusOnReply() {
    final replyTo = _comments.replyTo;
    if (replyTo != null && replyTo != _answered) _focus.requestFocus();
    _answered = replyTo;
  }

  @override
  void dispose() {
    _comments.removeListener(_focusOnReply);
    _controller.dispose();
    _ownFocus.dispose();
    super.dispose();
  }

  void _insert(String emoji) {
    final text = _controller.text;
    final at = _controller.selection;
    final start = at.isValid ? at.start : text.length;
    final end = at.isValid ? at.end : text.length;
    _controller.value = TextEditingValue(
      text: text.replaceRange(start, end, emoji),
      selection: TextSelection.collapsed(offset: start + emoji.length),
    );
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    final isReply = _comments.replyTo != null;
    final error = await _comments.send(text);
    if (error != null) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    if (!mounted) return;
    _controller.clear();
    _focus.unfocus();
    widget.onSent(isReply: isReply);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<NewsCommentsProvider>();
    if (!p.loaded || !p.enabled) return const SizedBox.shrink();
    return NewsCommentBox(
      controller: _controller,
      focus: _focus,
      replyingTo: p.replyTo,
      onCancelReply: () => p.setReplyTo(null),
      onEmoji: _insert,
      onSend: p.sending ? null : _send,
    );
  }
}
