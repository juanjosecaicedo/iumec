import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../core/utils/color_utils.dart';
import '../../../../../domain/entities/chat_mention.dart';
import '../../common/worship_avatar.dart';

/// One person in the @ list: their picture and name.
class ChatMentionTile extends StatelessWidget {
  final ChatMention person;
  final VoidCallback onTap;

  const ChatMentionTile({super.key, required this.person, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (person.isEveryone) return _everyone(context);
    final color = person.color;
    return ListTile(
      minTileHeight: 52,
      dense: true,
      onTap: onTap,
      leading: WorshipAvatar(
        person.name,
        size: 36,
        avatarUrl: person.avatarUrl,
        color: color == null ? null : parseHexColor(color),
      ),
      title: Text(person.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }

  /// @todos: the whole group, with a group icon.
  Widget _everyone(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      minTileHeight: 52,
      dense: true,
      onTap: onTap,
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: cs.primaryContainer,
        child: Icon(Icons.groups_outlined, size: 20, color: cs.primary),
      ),
      title: Text('@${person.name}', style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(context.tr('Avisar a todo el grupo'), style: TextStyle(color: cs.onSurfaceVariant)),
    );
  }
}
