import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/worship_chat_conversation.dart';
import '../../providers/worship_conversation_provider.dart';
import '../../widgets/worship/chat/worship_chat_meta_line.dart';
import '../../widgets/worship/chat/worship_conversation_view.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import 'worship_plan_detail_screen.dart';

class WorshipChatScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final subject = this.subject;
    final meta = subject?.meta;
    return WorshipScaffold(
      maxWidth: WorshipWidths.reading,
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title == null || title!.isEmpty
                  ? context.tr('Conversación')
                  : title!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (meta != null) WorshipChatMetaLine(meta),
          ],
        ),
        actions: [
          if (showPlanLink && subject != null && subject.isPlan)
            IconButton(
              tooltip: context.tr('Ver la programación'),
              icon: const Icon(Icons.calendar_today_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => WorshipPlanDetailScreen(planId: subject.id),
                ),
              ),
            ),
        ],
      ),
      body: WorshipConversationView(
        conversationId: conversationId,
        provider: provider,
      ),
    );
  }
}
