import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/worship_chat_time.dart';
import '../../../../domain/entities/worship_chat_message.dart';

/// What stays of a message deleted for everyone.
class WorshipChatDeletedBubble extends StatelessWidget {
  final WorshipChatMessage message;
  final bool mine;

  const WorshipChatDeletedBubble({
    super.key,
    required this.message,
    required this.mine,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final style = TextStyle(
      fontSize: 14,
      fontStyle: FontStyle.italic,
      color: cs.onSurfaceVariant,
    );
    final hour = worshipChatHour(
      message.createdAt,
      Localizations.localeOf(context).toString(),
    );
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          border: Border.all(color: cs.outlineVariant),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.block, size: 15, color: cs.onSurfaceVariant),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                context.tr(mine ? 'Eliminaste este mensaje' : 'Se eliminó este mensaje'),
                style: style,
              ),
            ),
            const SizedBox(width: 8),
            Text(hour, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
