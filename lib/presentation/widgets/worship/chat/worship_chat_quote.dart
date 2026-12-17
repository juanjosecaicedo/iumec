import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_chat_message.dart';

/// The message being answered, inside the answer's bubble.
class WorshipChatQuoteBox extends StatelessWidget {
  final WorshipChatQuote quote;
  final Color color;

  const WorshipChatQuoteBox(this.quote, {super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    final text = quote.isDeleted
        ? context.tr('Mensaje eliminado')
        : quote.body.isEmpty
        ? context.tr('Archivo adjunto')
        : quote.body;
    return Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (quote.senderName.isNotEmpty)
            Text(
              quote.senderName,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: color),
          ),
        ],
      ),
    );
  }
}
