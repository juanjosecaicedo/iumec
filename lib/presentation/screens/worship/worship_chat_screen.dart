import 'package:material_ui/material_ui.dart';
import '../../../domain/entities/chat_people_target.dart';
import '../../../domain/entities/worship_chat_conversation.dart';
import '../../providers/worship_conversation_provider.dart';
import '../../widgets/worship/chat/worship_chat_app_bar.dart';
import '../../widgets/worship/chat/worship_conversation_view.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../chat/open_chat_people.dart';

class WorshipChatScreen extends StatefulWidget {
  final int conversationId;
  final String? title;
  final WorshipChatSubject? subject;

  /// Set for a channel: who manages it and whether it is a team's.
  final WorshipChatConversation? channel;

  /// Set for a one to one chat among members: who the other one is.
  final WorshipChatConversation? direct;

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
        onRenamed: (name) => setState(() => _title = name),
        onCountChanged: (n) {
          if (mounted) setState(() => _peopleCount = n);
        },
      );

  VoidCallback? get _peopleAction {
    final subject = widget.subject;
    if (subject != null && subject.isTeam) {
      return () => _openPeople(
        ChatPeopleTarget.team(subject.id),
        churchName: subject.meta?.churchName,
      );
    }
    if (widget.channel != null) {
      return () => _openPeople(ChatPeopleTarget.channel(widget.conversationId));
    }
    return null;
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
    ),
    body: WorshipConversationView(
      conversationId: widget.conversationId,
      provider: widget.provider,
    ),
  );
}
