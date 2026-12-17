import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/worship_chat_conversation.dart';
import '../../providers/worship_conversation_provider.dart';
import '../../widgets/worship/chat/worship_chat_title.dart';
import '../../widgets/worship/chat/worship_conversation_view.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../chat/team_info_screen.dart';
import 'worship_plan_detail_screen.dart';

class WorshipChatScreen extends StatefulWidget {
  final int conversationId;
  final String? title;
  final WorshipChatSubject? subject;

  /// The calendar button to the plan; off when the plan itself opened this.
  final bool showPlanLink;
  final WorshipConversationProvider? provider;

  const WorshipChatScreen({
    super.key,
    required this.conversationId,
    this.title,
    this.subject,
    this.showPlanLink = true,
    this.provider,
  });

  @override
  State<WorshipChatScreen> createState() => _WorshipChatScreenState();
}

class _WorshipChatScreenState extends State<WorshipChatScreen> {
  /// Read again when the team's people are opened; null until then.
  int? _peopleCount;

  void _openTeam(WorshipChatSubject team) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => TeamInfoScreen(
        conversationId: widget.conversationId,
        teamId: team.id,
        name: widget.title ?? '',
        churchName: team.meta?.churchName,
        onCountChanged: (count) {
          if (mounted) setState(() => _peopleCount = count);
        },
      ),
    ),
  );

  void _openPlan(WorshipChatSubject plan) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => WorshipPlanDetailScreen(planId: plan.id),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final subject = widget.subject;
    final isTeam = subject != null && subject.isTeam;
    return WorshipScaffold(
      maxWidth: WorshipWidths.reading,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        title: WorshipChatTitle(
          title: widget.title,
          meta: subject?.meta?.withPeople(_peopleCount),
          onTap: isTeam ? () => _openTeam(subject) : null,
        ),
        actions: [
          if (isTeam)
            IconButton(
              tooltip: context.tr('Integrantes'),
              icon: const Icon(Icons.people_outline),
              onPressed: () => _openTeam(subject),
            ),
          if (widget.showPlanLink && subject != null && subject.isPlan)
            IconButton(
              tooltip: context.tr('Ver la programación'),
              icon: const Icon(Icons.calendar_today_outlined),
              onPressed: () => _openPlan(subject),
            ),
        ],
      ),
      body: WorshipConversationView(
        conversationId: widget.conversationId,
        provider: widget.provider,
      ),
    );
  }
}
