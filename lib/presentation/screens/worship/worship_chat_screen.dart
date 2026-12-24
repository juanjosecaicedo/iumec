import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/chat_people_target.dart';
import '../../../domain/entities/worship_chat_conversation.dart';
import '../../providers/worship_conversation_provider.dart';
import '../../widgets/worship/chat/worship_chat_app_bar.dart';
import '../../widgets/worship/chat/worship_conversation_view.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../chat/open_chat_people.dart';
import 'worship_chat_people_target.dart';

class WorshipChatScreen extends StatefulWidget {
  final int conversationId;
  final String? title;
  final WorshipChatSubject? subject;
  final WorshipChatConversation? channel; // who manages it, whose team
  final WorshipChatConversation? direct; // one to one: who the other one is
  final WorshipChatConversation? chat; // as listed: its photo, who changes it

  /// Off when the plan itself opened this chat.
  final bool showPlanLink;
  final WorshipConversationProvider? provider;

  const WorshipChatScreen({
    super.key,
    required this.conversationId,
    this.title,
    this.subject,
    this.channel,
    this.direct,
    this.chat,
    this.showPlanLink = true,
    this.provider,
  });

  /// The screen of a chat from the list, whatever kind it is.
  WorshipChatScreen.forChat(WorshipChatConversation chat, {super.key})
    : conversationId = chat.id,
      title = chat.name,
      subject = chat.subject,
      channel = chat.isChannel ? chat : null,
      direct = chat.isMemberDirect ? chat : null,
      chat = chat,
      showPlanLink = true,
      provider = null;

  @override
  State<WorshipChatScreen> createState() => _WorshipChatScreenState();
}

class _WorshipChatScreenState extends State<WorshipChatScreen> {
  int? _peopleCount;
  late String? _title = widget.title;

  void _openPeople(ChatPeopleTarget target, {String? churchName}) =>
      openChatPeople(
        context,
        conversationId: widget.conversationId,
        target: target,
        name: _title ?? '',
        churchName: churchName,
        editablePeople: widget.channel?.teamId == null,
        photoUrl: widget.chat?.photoUrl,
        canChangePhoto: widget.chat?.canChangePhoto ?? false,
        onRenamed: (name) => setState(() => _title = name),
        onCountChanged: (n) {
          if (mounted) setState(() => _peopleCount = n);
        },
      );

  VoidCallback? get _peopleAction {
    final people = worshipChatPeopleTarget(
      widget.subject,
      isChannel: widget.channel != null,
      conversationId: widget.conversationId,
    );
    if (people == null) return null;
    return () => _openPeople(people.target, churchName: people.churchName);
  }

  @override
  Widget build(BuildContext context) => WorshipScaffold(
    maxWidth: WorshipWidths.reading,
    appBar: worshipChatAppBar(
      context,
      title: _title,
      subject: widget.subject,
      peopleCount: _peopleCount,
      onPeople: _peopleAction,
      direct: widget.direct,
      showPlanLink: widget.showPlanLink,
      chat: widget.chat,
    ),
    body: WorshipConversationView(
      conversationId: widget.conversationId,
      provider: widget.provider,
    ),
  );
}
