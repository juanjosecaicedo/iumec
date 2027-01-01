import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/daily_verse_comments_provider.dart';
import '../../../providers/daily_verse_engagement_provider.dart';
import 'comment_send_button.dart';

/// Comment input. Anonymous visitors (when allowed) can add an optional name.
class CommentComposer extends StatefulWidget {
  const CommentComposer({super.key});

  @override
  State<CommentComposer> createState() => _CommentComposerState();
}

class _CommentComposerState extends State<CommentComposer> {
  final _body = TextEditingController();
  final _name = TextEditingController();

  @override
  void dispose() {
    _body.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final engagement = context.read<DailyVerseEngagementProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final author = engagement.viewer.isMember ? null : _name.text;
    final error = await context.read<DailyVerseCommentsProvider>().send(_body.text, authorName: author);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    unawaited(engagement.refresh());
    _body.clear();
    if (mounted) FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final engagement = context.watch<DailyVerseEngagementProvider>();
    final sending = context.watch<DailyVerseCommentsProvider>().sending;
    final anonymous = !engagement.viewer.isMember;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (anonymous) ...[
          TextField(
            controller: _name,
            maxLength: 120,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              isDense: true,
              counterText: '',
              prefixIcon: const Icon(LucideIcons.user, size: 18),
              hintText: context.tr('Tu nombre (opcional)'),
            ),
          ),
          const SizedBox(height: 8),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _body,
                minLines: 1,
                maxLines: 4,
                maxLength: engagement.config.commentsMaxLength,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(hintText: context.tr('Escribe un comentario…')),
              ),
            ),
            const SizedBox(width: 8),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _body,
              builder: (_, value, _) => CommentSendButton(
                enabled: value.text.trim().isNotEmpty,
                sending: sending,
                onPressed: _send,
              ),
            ),
          ],
        ),
        if (anonymous)
          Text(
            context.tr('Se publicará como “Anónimo” si no escribes tu nombre.'),
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
      ],
    );
  }
}
