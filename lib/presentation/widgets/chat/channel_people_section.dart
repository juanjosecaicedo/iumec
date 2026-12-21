import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/channel_people.dart';
import '../worship/common/worship_avatar.dart';
import 'chat_section_title.dart';

class ChannelPeopleSection extends StatelessWidget {
  final String title;
  final String? note;
  final String? emptyText;
  final List<ChannelPerson> people;

  /// The signed-in member, shown as "(tú)".
  final int memberId;

  /// Null when the member may not remove anyone.
  final ValueChanged<ChannelPerson>? onRemove;

  const ChannelPeopleSection({
    super.key,
    required this.title,
    required this.people,
    required this.memberId,
    this.note,
    this.emptyText,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final secondary = TextStyle(
      fontSize: 14,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChatSectionTitle(title, padding: const EdgeInsets.only(top: 26, bottom: 4)),
        if (note != null) Text(note!, style: secondary),
        if (people.isEmpty && emptyText != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(emptyText!, style: secondary),
          ),
        for (final person in people) _row(context, person),
      ],
    );
  }

  Widget _row(BuildContext context, ChannelPerson person) {
    final cs = Theme.of(context).colorScheme;
    final me = person.isMember(memberId);
    return Container(
      constraints: const BoxConstraints(minHeight: 60),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cs.outlineVariant)),
      ),
      child: Row(
        children: [
          WorshipAvatar(person.name, avatarUrl: person.avatarUrl),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              me ? '${person.name} (${context.tr('tú')})' : person.name,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ),
          if (onRemove != null)
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(44, 44),
                foregroundColor: cs.onSurfaceVariant,
              ),
              onPressed: () => onRemove!(person),
              child: Text(
                context.tr('Quitar'),
                semanticsLabel: '${context.tr('Quitar')} ${person.name}',
              ),
            ),
        ],
      ),
    );
  }
}
