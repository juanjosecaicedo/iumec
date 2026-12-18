import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/chat_people_target.dart';
import '../../../domain/entities/worship_chat_conversation.dart';
import '../../providers/worship_conversation_provider.dart';
import '../../widgets/worship/chat/plan_link_button.dart';
import '../../widgets/worship/chat/worship_chat_title.dart';
import '../../widgets/worship/chat/worship_conversation_view.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../chat/open_chat_people.dart';

class WorshipChatScreen extends StatefulWidget {
  final int conversationId;
  final String? title;
  final WorshipChatSubject? subject;

  /// Set for a channel: who manages it and whether it is a team's.
  final WorshipChatConversation? channel;

  /// Off when the plan itself opened this chat.
  final bool showPlanLink;
  final WorshipConversationProvider? provider;

  const WorshipChatScreen({
    super.key,
    required this.conversationId,
    this.title,
    this.subject,
    this.channel,
    this.showPlanLink = true,
    this.provider,
  });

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
  Widget build(BuildContext context) {
    final subject = widget.subject;
    final people = _peopleAction;
    return WorshipScaffold(
      maxWidth: WorshipWidths.reading,
      appBar: AppBar(
        scrolledUnderElevation: 0,
        title: WorshipChatTitle(
          title: _title,
          meta: subject?.meta?.withPeople(_peopleCount),
          onTap: people,
        ),
        actions: [
          if (people != null)
            IconButton(
              tooltip: context.tr('Integrantes'),
              icon: const Icon(Icons.people_outline),
              onPressed: people,
            ),
          if (widget.showPlanLink && subject != null && subject.isPlan)
            PlanLinkButton(subject.id),
        ],
      ),
      body: WorshipConversationView(
        conversationId: widget.conversationId,
        provider: widget.provider,
      ),
    );
  }
}
