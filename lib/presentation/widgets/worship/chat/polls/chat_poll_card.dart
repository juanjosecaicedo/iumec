import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../domain/entities/chat_poll.dart';
import '../../../../../domain/entities/worship_chat_message.dart';
import '../../../../providers/member_session_provider.dart';
import '../../../../providers/worship_conversation_provider.dart';
import '../../plan/plan_maybe_read.dart';
import '../worship_chat_scope.dart';
import 'chat_poll_option_tile.dart';
import 'chat_poll_votes_sheet.dart';

/// A poll inside the chat: tap an option to vote, and see who voted.
class ChatPollCard extends StatelessWidget {
  final WorshipChatMessage message;
  final ChatPoll poll;
  final Color ink;

  const ChatPollCard({super.key, required this.message, required this.poll, required this.ink});

  Future<void> _vote(BuildContext context, int optionId) async {
    final provider = maybeProvide<WorshipConversationProvider>(context);
    final me = maybeProvide<MemberSessionProvider>(context)?.profile;
    if (provider == null || me == null) return;
    final error = await provider.vote(message, optionId, memberId: me.id, name: me.fullName);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final memberId = WorshipChatScope.maybeOf(context)?.memberId;
    final mine = poll.mine(memberId);
    final voters = poll.voters;
    final muted = ink.withValues(alpha: 0.7);
    // On your own (dark) bubble the green would vanish: use its light tone.
    final cs = Theme.of(context).colorScheme;
    final accent = ink.computeLuminance() > 0.5 ? cs.primaryContainer : cs.primary;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 240, maxWidth: 360),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          Icon(Icons.bar_chart, size: 15, color: muted),
          const SizedBox(width: 5),
          Text(context.tr(poll.allowsMultiple ? 'Encuesta · varias respuestas' : 'Encuesta · una respuesta'),
              style: TextStyle(fontSize: 12, color: muted)),
        ]),
        const SizedBox(height: 4),
        Text(poll.question, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ink)),
        const SizedBox(height: 4),
        for (final o in poll.options)
          ChatPollOptionTile(
            option: o,
            mine: mine.contains(o.id),
            multiple: poll.allowsMultiple,
            voters: voters,
            ink: ink,
            accent: accent,
            onTap: () => _vote(context, o.id),
          ),
        Divider(height: 12, color: ink.withValues(alpha: 0.15)),
        Center(
          child: TextButton(
            onPressed: () => openChatPollVotes(context, poll),
            style: TextButton.styleFrom(minimumSize: const Size(44, 44), foregroundColor: accent),
            child: Text(
              context.tr(voters == 1 ? 'Ver votos · 1 persona' : 'Ver votos · {n} personas').replaceAll('{n}', '$voters'),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ]),
    );
  }
}
