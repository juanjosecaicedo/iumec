import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../core/utils/color_utils.dart';
import '../../../../../domain/entities/chat_reaction.dart';
import '../../common/worship_avatar.dart';
import 'chat_emoji_style.dart';

/// The people who reacted; the member's own row first, to take it back.
class ChatReactionsList extends StatelessWidget {
  final List<ChatReaction> people;
  final int memberId;
  final VoidCallback onRemoveMine;

  const ChatReactionsList({super.key, required this.people, required this.memberId, required this.onRemoveMine});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: 6),
      children: [
        for (final r in people)
          ListTile(
            minTileHeight: 58,
            onTap: r.isBy(memberId) ? onRemoveMine : null,
            leading: WorshipAvatar(
              r.name,
              size: 38,
              color: r.color == null ? null : parseHexColor(r.color!),
              ring: true,
              avatarUrl: r.avatarUrl,
            ),
            title: Text(r.isBy(memberId) ? context.tr('Tú') : r.name),
            subtitle: r.isBy(memberId)
                ? Text(context.tr('Toca para quitar tu reacción'), style: TextStyle(color: cs.onSurfaceVariant))
                : null,
            trailing: Text(r.emoji, style: chatEmojiStyle(24)),
          ),
      ],
    );
  }
}
