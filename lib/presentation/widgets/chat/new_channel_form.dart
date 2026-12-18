import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/channel_people.dart';
import 'chat_section_title.dart';

class NewChannelForm extends StatelessWidget {
  final TextEditingController name;
  final List<(int, String)> ledTeams;

  /// Null: the people chosen below.
  final int? teamId;
  final List<ChannelPerson> people;
  final String? error;
  final ValueChanged<int?> onTeamChanged;
  final VoidCallback onPick;
  final ValueChanged<ChannelPerson> onRemove;

  const NewChannelForm({
    super.key,
    required this.name,
    required this.ledTeams,
    required this.teamId,
    required this.people,
    required this.error,
    required this.onTeamChanged,
    required this.onPick,
    required this.onRemove,
  });

  Widget _option(BuildContext context, int? id, String title, String? sub) {
    final cs = Theme.of(context).colorScheme;
    final on = teamId == id;
    return ListTile(
      minTileHeight: 56,
      selected: on,
      selectedColor: cs.primary,
      selectedTileColor: cs.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Text(title),
      subtitle: sub == null ? null : Text(sub),
      trailing: on ? const Icon(Icons.check) : null,
      onTap: () => onTeamChanged(id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        TextField(
          controller: name,
          autofocus: true,
          maxLength: 80,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: context.tr('Nombre del canal')),
        ),
        if (ledTeams.isNotEmpty) ...[
          ChatSectionTitle(context.tr('¿Para quién?'), padding: const EdgeInsets.only(top: 8, bottom: 4)),
          _option(context, null, context.tr('Personas que elijas'), null),
          for (final (id, team) in ledTeams)
            _option(
              context,
              id,
              context.tr('Todo el equipo {name}').replaceAll('{name}', team),
              context.tr('Incluye a quien entre después al equipo.'),
            ),
        ],
        if (teamId == null) ...[
          ChatSectionTitle(context.tr('Personas'), padding: const EdgeInsets.only(top: 16, bottom: 8)),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in people)
                InputChip(label: Text(p.name), onDeleted: () => onRemove(p)),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onPick,
            icon: const Icon(Icons.person_add_alt_outlined),
            label: Text(context.tr('Elegir personas')),
          ),
        ],
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(context.tr(error!), style: TextStyle(color: cs.error)),
          ),
      ],
    );
  }
}
