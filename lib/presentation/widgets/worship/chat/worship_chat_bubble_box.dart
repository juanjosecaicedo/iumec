import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/emoji_text.dart';
import '../../../../domain/entities/worship_chat_message.dart';
import 'format/chat_formatted_text.dart';
import 'worship_chat_scope.dart';
import 'polls/chat_poll_card.dart';
import 'worship_chat_attachments.dart';
import 'worship_chat_quote.dart';
import 'worship_chat_sticker_box.dart';

/// The body of a message: quote, files and text in a bubble. A message of only
/// one to three emojis is shown large and without the bubble.
class WorshipChatBubbleBox extends StatelessWidget {
  final WorshipChatMessage message;
  final bool mine;

  const WorshipChatBubbleBox({super.key, required this.message, required this.mine});

  @override
  Widget build(BuildContext context) {
    if (message.sticker != null) {
      return WorshipChatStickerBox(message: message, mine: mine);
    }
    final cs = Theme.of(context).colorScheme;
    final text = message.body;
    final files =
        message.attachments.isNotEmpty || message.pendingFiles.isNotEmpty;
    final quote = message.quote;
    if (!files && quote == null && isOnlyEmojis(text)) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Text(text.trim(), style: const TextStyle(fontSize: 40, height: 1.2)),
      );
    }
    // Your messages: a soft green, with the same ink as everyone else's.
    final ink = cs.onSurface;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: mine ? cs.primaryContainer : cs.surfaceContainer,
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
          if (message.poll != null)
            ChatPollCard(message: message, poll: message.poll!, ink: ink)
          else if (text.isNotEmpty)
            ChatFormattedText(
              text,
              style: TextStyle(fontSize: 15, height: 1.4, color: ink),
              mentions: message.mentions,
              onOpenMember: WorshipChatScope.maybeOf(context)?.onOpenProfile,
            )
          else if (!files)
            Text(context.tr('Archivo adjunto'), style: TextStyle(fontSize: 15, height: 1.4, color: ink)),
        ],
      ),
    );
  }
}
