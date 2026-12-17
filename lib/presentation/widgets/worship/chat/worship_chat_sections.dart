import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';
import '../../chat/chat_section_title.dart';
import 'worship_chat_tile.dart';

/// The chats, with the member's teams first when there are any.
class WorshipChatSections extends StatelessWidget {
  final List<WorshipChatConversation> chats;
  final int? selectedId;
  final ValueChanged<WorshipChatConversation> onOpen;

  const WorshipChatSections({
    super.key,
    required this.chats,
    required this.onOpen,
    this.selectedId,
  });

  @override
  Widget build(BuildContext context) {
    final teams = chats.where((c) => c.isTeam).toList();
    final others = chats.where((c) => !c.isTeam).toList();
    final rows = <Object>[
      if (teams.isNotEmpty) ...[context.tr('Mis equipos'), ...teams],
      if (teams.isNotEmpty && others.isNotEmpty) context.tr('Programaciones'),
      ...others,
    ];
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: rows.length,
      itemBuilder: (context, i) {
        final row = rows[i];
        if (row is! WorshipChatConversation) return ChatSectionTitle('$row');
        return ColoredBox(
          color: row.id == selectedId
              ? Theme.of(context).colorScheme.surfaceContainerHigh
              : Colors.transparent,
          child: WorshipChatTile(chat: row, onTap: () => onOpen(row)),
        );
      },
    );
  }
}
