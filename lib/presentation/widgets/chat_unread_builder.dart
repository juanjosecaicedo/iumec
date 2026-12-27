import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../core/di/injection.dart';
import '../providers/member_session_provider.dart';
import '../providers/worship_chats_provider.dart';

/// How many chat messages the member has not read, kept up to date while the
/// navigation is on screen. Zero for whoever has not signed in.
class ChatUnreadBuilder extends StatefulWidget {
  final Widget Function(BuildContext context, int unread) builder;
  final WorshipChatsProvider? provider;

  const ChatUnreadBuilder({super.key, required this.builder, this.provider});

  @override
  State<ChatUnreadBuilder> createState() => _ChatUnreadBuilderState();
}

class _ChatUnreadBuilderState extends State<ChatUnreadBuilder> {
  late final WorshipChatsProvider _chats = widget.provider ?? sl<WorshipChatsProvider>();
  int? _member;

  @override
  void initState() {
    super.initState();
    // The member's session is only restored by the screens that need it, so
    // on the home screen nobody had read it yet and the count stayed at zero
    // until the chats were opened. Restore it here (it runs once).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MemberSessionProvider>().init();
    });
  }

  void _follow(int? member) {
    if (member == _member) return;
    if (_member != null) _chats.stopLive();
    _member = member;
    if (member == null) return;
    _chats.goLive(member);
    _chats.load(silent: true);
  }

  @override
  void dispose() {
    if (_member != null) _chats.stopLive();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final member = context.watch<MemberSessionProvider>().profile?.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _follow(member);
    });
    return ListenableBuilder(
      listenable: _chats,
      builder: (context, _) =>
          widget.builder(context, member == null ? 0 : _chats.totalUnread),
    );
  }
}
