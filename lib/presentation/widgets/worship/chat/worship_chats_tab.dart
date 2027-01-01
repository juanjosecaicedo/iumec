import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/chat_push.dart';
import '../../../../domain/entities/member_chat_settings.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';
import '../../../providers/worship_chats_provider.dart';
import '../../../screens/worship/worship_chat_screen.dart';
import '../common/worship_master_detail.dart';
import 'member_chat_settings_loader.dart';
import 'worship_chats_pane.dart';

class WorshipChatsTab extends StatefulWidget {
  final WorshipChatsProvider? provider;

  /// A chat to open as soon as the list is here (from a notification).
  final int? initialConversationId;

  const WorshipChatsTab({super.key, this.provider, this.initialConversationId});

  @override
  State<WorshipChatsTab> createState() => _WorshipChatsTabState();
}

class _WorshipChatsTabState extends State<WorshipChatsTab> {
  late final WorshipChatsProvider _provider =
      widget.provider ?? sl<WorshipChatsProvider>();
  WorshipChatConversation? _selected;
  bool _beside = false;
  MemberChatSettings? _settings;
  StreamSubscription<Map<String, dynamic>>? _pushes;

  @override
  void initState() {
    super.initState();
    _pushes = listenChatPushes((_) => _provider.load(silent: true));
    _provider.addListener(_dropDeleted);
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _pushes?.cancel();
    _provider.removeListener(_dropDeleted);
    super.dispose();
  }

  /// A chat open beside the list closes when it is deleted.
  void _dropDeleted() {
    final id = _selected?.id;
    if (id != null && !_provider.loading && !_provider.items.any((c) => c.id == id)) setState(() => _selected = null);
  }

  Future<void> _start() async {
    if (!mounted) return;
    loadMemberChatSettings().then((s) { if (mounted) setState(() => _settings = s); });
    await _provider.load();
    final id = widget.initialConversationId;
    final chat = id == null ? null : _provider.items.where((c) => c.id == id).firstOrNull;
    if (mounted && chat != null) await _open(chat, beside: _beside);
  }

  /// On wide screens the chat opens beside the list; on phones, on top of it.
  Future<void> _open(WorshipChatConversation chat, {required bool beside}) async {
    if (beside) {
      setState(() => _selected = chat);
      _provider.load(); // its unread count is cleared
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => WorshipChatScreen.forChat(chat)),
    );
    if (mounted) _provider.load();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final beside = _beside = WorshipMasterDetail.fits(c.maxWidth);
        final list = WorshipChatsPane(
          provider: _provider,
          settings: _settings,
          selectedId: beside ? _selected?.id : null,
          onOpen: (chat) => _open(chat, beside: beside),
        );
        if (!beside) return list;
        final selected = _selected;
        return WorshipMasterDetail(
          master: list,
          detail: selected == null ? null : WorshipChatScreen.forChat(selected),
          detailKey: ValueKey(selected?.id),
          emptyIcon: Icons.chat_bubble_outline,
          emptyText: 'Elige un chat para verlo aquí',
        );
      },
    );
  }
}
