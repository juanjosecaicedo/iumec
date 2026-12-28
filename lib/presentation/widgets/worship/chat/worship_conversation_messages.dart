import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_conversation_provider.dart';
import '../../../screens/chat/chat_member_profile_screen.dart';
import 'pins/chat_pinned_bar.dart';
import 'reactions/chat_reactions_sheet.dart';
import 'worship_chat_message_menu.dart';
import 'worship_chat_message_list.dart';

/// The messages of an open conversation, or a hint while there are none.
class WorshipConversationMessages extends StatelessWidget {
  final WorshipConversationProvider provider;
  final int memberId;

  const WorshipConversationMessages({
    super.key,
    required this.provider,
    required this.memberId,
  });

  @override
  Widget build(BuildContext context) {
    if (provider.messages.isEmpty) {
      return Center(
        child: Text(context.tr('Aún no hay mensajes. Escribe el primero.')),
      );
    }
    return WorshipChatMessageList(
      messages: provider.messages,
      memberId: memberId,
      loadingOlder: provider.loadingOlder,
      onNearTop: provider.loadOlder,
      onRetry: provider.retry,
      onReply: provider.startReply,
      onLoadUntil: provider.loadUntil,
      top: provider.pins.pinned.isEmpty ? null : ChatPinnedBar(pinned: provider.pins.pinned),
      onOpenProfile: (id) => openChatMemberProfile(
        context,
        conversationId: provider.conversationId,
        memberId: id,
      ),
      onShowReactions: (m) => openChatReactions(
        context,
        m,
        memberId: memberId,
        onRemoveMine: () => provider.react(m, null, memberId: memberId, name: ''),
      ),
      onActions: (m) => openWorshipChatMessageMenu(
        context,
        provider,
        m,
        memberId: memberId,
      ),
    );
  }
}
