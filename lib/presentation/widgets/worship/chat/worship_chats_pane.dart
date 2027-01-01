import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/member_chat_settings.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';
import '../../../providers/worship_chats_provider.dart';
import '../../chat/new_chat_button.dart';
import 'select/chat_selection.dart';
import 'select/chat_selection_bar.dart';
import 'worship_chat_list.dart';

/// The chats list with its title and, where allowed, the "Nuevo" button.
/// Pressing and holding picks chats, as in WhatsApp, and the title becomes
/// the bar of actions on them.
class WorshipChatsPane extends StatefulWidget {
  final WorshipChatsProvider provider;
  final MemberChatSettings? settings;
  final int? selectedId;
  final ValueChanged<WorshipChatConversation> onOpen;

  const WorshipChatsPane({
    super.key,
    required this.provider,
    required this.settings,
    required this.selectedId,
    required this.onOpen,
  });

  @override
  State<WorshipChatsPane> createState() => _WorshipChatsPaneState();
}

class _WorshipChatsPaneState extends State<WorshipChatsPane> {
  final _selection = ChatSelection();

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  /// Teams the member leads, for a channel of the whole team.
  List<(int, String)> get _ledTeams => [
    for (final c in widget.provider.items)
      if (c.isTeam && c.viewerLabel == 'Líder' && c.subject != null)
        (c.subject!.id, c.name ?? ''),
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _selection,
      builder: (context, _, _) => PopScope(
        // Back first drops the picked chats, as in WhatsApp.
        canPop: !_selection.active,
        onPopInvokedWithResult: (popped, _) => popped ? null : _selection.clear(),
        child: _scaffold(context),
      ),
    );
  }

  Widget _scaffold(BuildContext context) {
    final settings = widget.settings;
    final provider = widget.provider;
    final onOpen = widget.onOpen;
    final picking = _selection.active;
    return Scaffold(
      appBar: picking
          ? ChatSelectionBar(selection: _selection, provider: provider)
          : AppBar(
              elevation: 0,
              scrolledUnderElevation: 0,
              title: Text(context.tr('Chats')),
            ),
      floatingActionButton: !picking && settings != null && settings.canStartChats
          ? NewChatButton(
              settings: settings,
              ledTeams: _ledTeams,
              onCreated: (chat) {
                provider.load(silent: true);
                onOpen(chat);
              },
            )
          : null,
      body: WorshipChatList(
        provider: provider,
        selectedId: widget.selectedId,
        onOpen: onOpen,
        selection: _selection,
      ),
    );
  }
}
