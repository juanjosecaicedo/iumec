import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';
import '../../chat/chat_section_title.dart';
import '../../member_avatar/avatar_ring.dart';
import '../../member_avatar/precache_avatars.dart';
import 'select/chat_selection.dart';
import 'worship_chat_tile.dart';

/// The chats by kind: teams, channels, direct messages and schedules.
class WorshipChatSections extends StatelessWidget {
  final List<WorshipChatConversation> chats;
  final int? selectedId;
  final ValueChanged<WorshipChatConversation> onOpen;

  /// The chats picked by pressing and holding.
  final ChatSelection? selection;

  const WorshipChatSections({
    super.key,
    required this.chats,
    required this.onOpen,
    this.selectedId,
    this.selection,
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
        final pick = selection;
        final picked = pick?.has(row.id) ?? false;
        final cs = Theme.of(context).colorScheme;
        return ColoredBox(
          color: picked
              ? cs.primaryContainer
              : row.id == selectedId
              ? cs.surfaceContainerHigh
              : Colors.transparent,
          child: WorshipChatTile(
            chat: row,
            selected: picked,
            onTap: () => pick != null && pick.active ? pick.toggle(row.id) : onOpen(row),
            onLongPress: pick == null ? null : () => pick.toggle(row.id),
          ),
        );
      },
    );
  }
}
