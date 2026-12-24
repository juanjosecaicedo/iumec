import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../domain/entities/chat_reaction.dart';
import '../../../../../domain/entities/worship_chat_message.dart';
import '../worship_chat_scope.dart';

/// The pill under the bubble: up to 3 emojis and the total, tinted when the
/// member reacted. A tap shows who reacted.
class ChatReactionChips extends StatelessWidget {
  final WorshipChatMessage message;
  final int? memberId;

  const ChatReactionChips({super.key, required this.message, this.memberId});

  @override
  Widget build(BuildContext context) {
    if (message.reactions.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final groups = groupChatReactions(message.reactions);
    final total = message.reactions.length;
    final mine = memberId != null && message.reactionOf(memberId!) != null;
    final open = WorshipChatScope.maybeOf(context)?.onShowReactions;
    final summary = groups.map((g) => '${g.emoji} ${g.count}').join(', ');
    return Transform.translate(
      offset: const Offset(0, -6),
      child: Semantics(
        button: true,
        label: context.tr('Reacciones: {summary}. Ver quién reaccionó').replaceAll('{summary}', summary),
        excludeSemantics: true,
        child: Material(
          color: mine ? cs.primaryContainer : cs.surface,
          shape: StadiumBorder(side: BorderSide(color: mine ? cs.primary : cs.outlineVariant, width: 1.5)),
          elevation: 1,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: open == null ? null : () => open(message),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 30, minWidth: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(groups.take(3).map((g) => g.emoji).join(), style: const TextStyle(fontSize: 15)),
                    if (total > 1) ...[
                      const SizedBox(width: 3),
                      Text('$total', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cs.onSurfaceVariant)),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
