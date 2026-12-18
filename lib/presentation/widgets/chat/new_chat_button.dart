import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/member_chat_settings.dart';
import '../../../domain/entities/worship_chat_conversation.dart';
import '../../screens/chat/new_channel_screen.dart';
import '../../screens/chat/new_direct_chat_screen.dart';

/// "Nuevo": a one to one chat or a channel, as far as the system allows.
/// Hands over the chat once it exists.
class NewChatButton extends StatelessWidget {
  final MemberChatSettings settings;
  final List<(int, String)> ledTeams;
  final ValueChanged<WorshipChatConversation> onCreated;

  const NewChatButton({
    super.key,
    required this.settings,
    required this.ledTeams,
    required this.onCreated,
  });

  Future<void> _choose(BuildContext context) async {
    final direct = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (settings.directMessages)
              ListTile(
                minTileHeight: 56,
                leading: const Icon(Icons.person_outline),
                title: Text(sheet.tr('Mensaje directo')),
                subtitle: Text(sheet.tr('Escríbele a una persona')),
                onTap: () => Navigator.of(sheet).pop(true),
              ),
            if (settings.channels)
              ListTile(
                minTileHeight: 56,
                leading: const Icon(Icons.tag),
                title: Text(sheet.tr('Canal nuevo')),
                subtitle: Text(sheet.tr('Un grupo con varias personas')),
                onTap: () => Navigator.of(sheet).pop(false),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (direct == null || !context.mounted) return;
    final chat = await Navigator.of(context).push<WorshipChatConversation>(
      MaterialPageRoute(
        builder: (_) => direct
            ? const NewDirectChatScreen()
            : NewChannelScreen(ledTeams: ledTeams),
      ),
    );
    if (chat != null) onCreated(chat);
  }

  @override
  Widget build(BuildContext context) => FloatingActionButton.extended(
    onPressed: () => _choose(context),
    icon: const Icon(Icons.edit_outlined),
    label: Text(context.tr('Nuevo')),
  );
}
