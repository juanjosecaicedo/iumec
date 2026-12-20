import 'package:material_ui/material_ui.dart';
import '../../../providers/member_session_provider.dart';
import '../../../providers/worship_chats_provider.dart';
import '../plan/plan_maybe_read.dart';

/// Keeps the chats list up to date as messages arrive, while it is on screen.
class WorshipChatsLive extends StatefulWidget {
  final WorshipChatsProvider provider;
  final Widget child;

  const WorshipChatsLive({super.key, required this.provider, required this.child});

  @override
  State<WorshipChatsLive> createState() => _WorshipChatsLiveState();
}

class _WorshipChatsLiveState extends State<WorshipChatsLive> {
  @override
  void initState() {
    super.initState();
    final me = maybeProvide<MemberSessionProvider>(context)?.profile?.id;
    widget.provider.goLive(me);
  }

  @override
  void dispose() {
    widget.provider.stopLive();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
