import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_chat_message.dart';
import 'worship_chat_scope.dart';
import '../../../../core/utils/chat_format.dart';

/// The message being answered, inside the answer's bubble. A tap goes to it.
class WorshipChatQuoteBox extends StatelessWidget {
  final WorshipChatQuote quote;
  final Color color;

  const WorshipChatQuoteBox(this.quote, {super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    final sticker = quote.isDeleted ? null : quote.stickerUrl;
    final text = quote.isDeleted
        ? context.tr('Mensaje eliminado')
        : sticker != null
        ? context.tr('Sticker')
        : quote.body.isEmpty
        ? context.tr('Archivo adjunto')
        : chatPlainText(quote.body);
    final jump = WorshipChatScope.maybeOf(context)?.onJumpTo;
    final id = quote.id;
    final box = Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      constraints: const BoxConstraints(minHeight: 44),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (quote.senderName.isNotEmpty)
                  Text(
                    quote.senderName,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
                  ),
                Text(
                  text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: color),
                ),
              ],
            ),
          ),
          if (sticker != null) ...[
            const SizedBox(width: 8),
            Image.network(
              // On the web the storage has no CORS: draw it as an <img> then.
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              sticker,
              width: 36,
              height: 36,
              errorBuilder: (_, _, _) => const SizedBox.square(dimension: 36),
            ),
          ],
        ],
      ),
    );
    if (jump == null || id == null || id <= 0 || quote.isDeleted) return box;
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: '${context.tr('Ir al mensaje original de {name}').replaceAll('{name}', quote.senderName)}: $text',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(onTap: () => jump(id), child: box),
      ),
    );
  }
}
