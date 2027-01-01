import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_conversation_provider.dart';
import 'worship_chat_banner_for.dart';
import 'worship_chat_composer.dart';
import 'worship_chat_scope.dart';
import 'worship_chat_typing_line.dart';
import 'worship_conversation_messages.dart';

/// The messages, who is writing, and the message bar of a loaded conversation.
class WorshipConversationBody extends StatelessWidget {
  final WorshipConversationProvider provider;
  final int memberId;
  final String name;
  final ValueChanged<String> onTextChanged;

  const WorshipConversationBody({
    super.key,
    required this.provider,
    required this.memberId,
    required this.name,
    required this.onTextChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Polls, pins and the clip reach the conversation without passing it down.
    return ChangeNotifierProvider<WorshipConversationProvider>.value(
      value: provider,
      child: Column(
      children: [
        Expanded(
          child: WorshipConversationMessages(
            provider: provider,
            memberId: memberId,
          ),
        ),
        WorshipChatTypingLine(typers: provider.typers),
        WorshipChatScope(
          onSticker: (s) =>
              provider.sendSticker(s, memberId: memberId, name: name),
          child: WorshipChatComposer(
          onTextChanged: onTextChanged,
          editing: provider.editing,
          banner: worshipChatBannerFor(context, provider, memberId),
          onEdit: (text, mentions) async {
            final error = await provider.saveEdit(text, mentions: mentions);
            if (error == null || !context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.tr(error))),
            );
          },
          onSend: (t, files, mentions) =>
              provider.send(t, memberId: memberId, name: name, files: files, mentions: mentions),
          ),
        ),
      ],
      ),
    );
  }
}
