import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/worship_chat_message.dart';
import 'worship_chat_quote.dart';

/// A sticker goes big and with no bubble, as in WhatsApp; what it answers
/// sits above it in a small box.
class WorshipChatStickerBox extends StatelessWidget {
  static const size = 140.0;

  final WorshipChatMessage message;
  final bool mine;

  const WorshipChatStickerBox({super.key, required this.message, required this.mine});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final sticker = message.sticker!;
    final quote = message.quote;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        if (quote != null)
          Container(
            constraints: const BoxConstraints(maxWidth: 240),
            padding: const EdgeInsets.fromLTRB(6, 6, 6, 0),
            decoration: BoxDecoration(
              color: cs.surfaceContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: WorshipChatQuoteBox(quote, color: cs.onSurface),
          ),
        Semantics(
          image: true,
          label: sticker.name,
          child: CachedNetworkImage(
            imageUrl: sticker.url,
            width: size,
            height: size,
            fit: BoxFit.contain,
            placeholder: (_, _) => const SizedBox(width: size, height: size),
            errorWidget: (_, _, _) => SizedBox(
              width: size,
              height: size,
              child: Icon(Icons.broken_image_outlined, color: cs.onSurfaceVariant),
            ),
          ),
        ),
      ],
    );
  }
}
