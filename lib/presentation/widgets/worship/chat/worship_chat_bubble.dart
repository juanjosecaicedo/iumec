import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_chat_message.dart';
import '../common/worship_avatar.dart';
import 'worship_chat_attachments.dart';
import 'worship_chat_bubble_footer.dart';
import 'worship_chat_quote.dart';
import 'worship_chat_sender_label.dart';

class WorshipChatBubble extends StatelessWidget {
  final WorshipChatMessage message;
  final bool mine;
  final VoidCallback? onRetry;

  const WorshipChatBubble({
    super.key,
    required this.message,
    required this.mine,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final failed = message.status == WorshipChatMessageStatus.failed;
    final text = message.body;
    final files =
        message.attachments.isNotEmpty || message.pendingFiles.isNotEmpty;
    final ink = mine ? cs.surface : cs.onSurface;
    final quote = message.quote;
    final bubble = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: mine ? cs.onSurface : cs.surfaceContainer,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(mine ? 18 : 6),
          bottomRight: Radius.circular(mine ? 6 : 18),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (quote != null) WorshipChatQuoteBox(quote, color: ink),
          if (files) WorshipChatAttachments(message, color: ink),
          if (text.isNotEmpty || !files)
            Text(
              text.isEmpty ? context.tr('Archivo adjunto') : text,
              style: TextStyle(fontSize: 15, height: 1.4, color: ink),
            ),
        ],
      ),
    );
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.84,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!mine) ...[
              WorshipAvatar(message.senderName, size: 28),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment: mine
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  if (!mine)
                    WorshipChatSender(
                      name: message.senderName,
                      label: message.senderLabel,
                    ),
                  bubble,
                  WorshipChatBubbleFooter(
                    message: message,
                    failed: failed,
                    onRetry: onRetry,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
