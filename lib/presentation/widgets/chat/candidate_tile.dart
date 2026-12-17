import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/channel_people.dart';
import '../worship/common/worship_avatar.dart';

class CandidateTile extends StatelessWidget {
  final ChannelPerson person;
  final bool selected;
  final VoidCallback onTap;

  const CandidateTile({
    super.key,
    required this.person,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final avatar = WorshipAvatar(person.name);
    if (person.inTeam) {
      return ListTile(
        enabled: false,
        minTileHeight: 60,
        leading: avatar,
        title: Text(person.name),
        subtitle: Text(context.tr('Ya está en el equipo')),
      );
    }
    return CheckboxListTile(
      value: selected,
      onChanged: (_) => onTap(),
      secondary: avatar,
      title: Text(person.name),
    );
  }
}
