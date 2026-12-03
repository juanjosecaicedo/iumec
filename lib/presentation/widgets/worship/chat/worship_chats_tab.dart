import 'package:material_ui/material_ui.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';
import '../../../providers/worship_chats_provider.dart';
import '../../../screens/worship/worship_chat_screen.dart';
import '../common/worship_master_detail.dart';
import 'worship_chat_list.dart';

class WorshipChatsTab extends StatefulWidget {
  final WorshipChatsProvider? provider;
  const WorshipChatsTab({super.key, this.provider});

  @override
  State<WorshipChatsTab> createState() => _WorshipChatsTabState();
}

class _WorshipChatsTabState extends State<WorshipChatsTab> {
  late final WorshipChatsProvider _provider =
      widget.provider ?? sl<WorshipChatsProvider>();
  WorshipChatConversation? _selected;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _provider.load();
    });
  }

  /// On wide screens the chat opens beside the list; on phones, on top of it.
  Future<void> _open(WorshipChatConversation chat, {required bool beside}) async {
    if (beside) {
      setState(() => _selected = chat);
      _provider.load(); // its unread count is cleared
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => _chatScreen(chat)),
    );
    if (mounted) _provider.load();
  }

  Widget _chatScreen(WorshipChatConversation chat) => WorshipChatScreen(
    conversationId: chat.id,
    title: chat.name,
    subject: chat.subject,
  );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final beside = WorshipMasterDetail.fits(c.maxWidth);
        final list = Scaffold(
          appBar: AppBar(
            elevation: 0,
            scrolledUnderElevation: 0,
            title: Text(context.tr('Chats')),
          ),
          body: WorshipChatList(
            provider: _provider,
            selectedId: beside ? _selected?.id : null,
            onOpen: (chat) => _open(chat, beside: beside),
          ),
        );
        if (!beside) return list;
        final selected = _selected;
        return WorshipMasterDetail(
          master: list,
          detail: selected == null ? null : _chatScreen(selected),
          detailKey: ValueKey(selected?.id),
          emptyIcon: Icons.chat_bubble_outline,
          emptyText: 'Elige un chat para verlo aquí',
        );
      },
    );
  }
}
