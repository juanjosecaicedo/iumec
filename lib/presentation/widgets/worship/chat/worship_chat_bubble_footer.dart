import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/worship_chat_time.dart';
import '../../../../domain/entities/worship_chat_message.dart';
import 'reactions/chat_reaction_chips.dart';
import 'worship_chat_scope.dart';

class WorshipChatBubbleFooter extends StatelessWidget {
  final WorshipChatMessage message;
  final bool failed;
  final VoidCallback? onRetry;
  final bool mine;
  const WorshipChatBubbleFooter({
    super.key,
    required this.message,
    required this.failed,
    this.onRetry,
    this.mine = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();
    if (failed) {
      return InkWell(
        onTap: onRetry,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Text(
            context.tr('No se envió. Toca para reintentar'),
            style: TextStyle(fontSize: 12, color: cs.error),
          ),
        ),
      );
    }
    final sending = message.status == WorshipChatMessageStatus.sending;
    final hour = worshipChatHour(message.createdAt, locale);
    final time = Padding(
      padding: const EdgeInsets.only(top: 2, left: 4, right: 4),
      child: Text(
        sending
            ? context.tr('Enviando…')
            : message.editedAt != null
            ? '${context.tr('Editado')} · $hour'
            : hour,
        style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
      ),
    );
    if (message.reactions.isEmpty) return time;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        ChatReactionChips(message: message, memberId: WorshipChatScope.maybeOf(context)?.memberId),
        time,
      ],
    );
  }
}
