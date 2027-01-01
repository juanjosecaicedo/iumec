import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';
import '../../chat/chat_section_title.dart';
import '../../member_avatar/avatar_ring.dart';
import '../../member_avatar/precache_avatars.dart';
import 'worship_chat_tile.dart';

/// The chats by kind: teams, channels, direct messages and schedules.
class WorshipChatSections extends StatelessWidget {
  final List<WorshipChatConversation> chats;
  final int? selectedId;
  final ValueChanged<WorshipChatConversation> onOpen;

  /// Pressing and holding a chat: offers to delete it.
  final ValueChanged<WorshipChatConversation>? onDelete;

  const WorshipChatSections({
    super.key,
    required this.chats,
    required this.onOpen,
    this.selectedId,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    // Pictures of the first chats ready before they are drawn.
    precacheAvatars(
      context,
      chats.take(30).map((c) => c.photoUrl ?? c.avatarUrl),
      AvatarRing.innerSize(44),
    );
    final groups = [
      ('Mis equipos', chats.where((c) => c.isTeam).toList()),
      ('Canales', chats.where((c) => c.isChannel).toList()),
      ('Mensajes directos', chats.where((c) => c.isMemberDirect).toList()),
      (
        'Programaciones',
        chats.where((c) => !c.isTeam && !c.isChannel && !c.isMemberDirect).toList(),
      ),
    ].where((g) => g.$2.isNotEmpty).toList();
    // A title only says something when there is more than one kind.
    final rows = <Object>[
      for (final (title, items) in groups) ...[
        if (groups.length > 1) context.tr(title),
        ...items,
      ],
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
          child: WorshipChatTile(
            chat: row,
            onTap: () => onOpen(row),
            onLongPress: onDelete == null ? null : () => onDelete!(row),
          ),
        );
      },
    );
  }
}
