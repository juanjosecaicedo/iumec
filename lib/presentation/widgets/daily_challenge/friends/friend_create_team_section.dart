import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import 'friend_stepper_row.dart';

/// Teams: the creator's team name and its size; everyone on their own: how many play.
class FriendCreateTeamSection extends StatelessWidget {
  final bool isTeams;
  final TextEditingController teamName;
  final int size;
  final int maxSize;
  final int players;
  final int maxPlayers;
  final int bonus;
  final ValueChanged<int> onSize;
  final ValueChanged<int> onPlayers;
  final FormFieldValidator<String> validator;

  const FriendCreateTeamSection({
    super.key,
    required this.isTeams,
    required this.teamName,
    required this.size,
    required this.maxSize,
    required this.players,
    required this.maxPlayers,
    required this.bonus,
    required this.onSize,
    required this.onPlayers,
    required this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (!isTeams) {
      return Padding(
        padding: const EdgeInsets.only(top: 20),
        child: FriendStepperRow(
          title: context.tr('Máximo de participantes'),
          subtitle: context.tr('Cada quien suma sus propios puntos'),
          value: players,
          min: 3,
          max: maxPlayers,
          onChanged: onPlayers,
        ),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 10),
        child: Text(context.tr('Nombre de tu equipo'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
      ),
      TextFormField(
        controller: teamName,
        maxLength: 40,
        validator: validator,
        decoration: InputDecoration(hintText: context.tr('Ej.: Los Levitas'), border: const OutlineInputBorder()),
      ),
      const SizedBox(height: 8),
      FriendStepperRow(
        title: context.tr('Personas por equipo'),
        subtitle: context.tr('Mínimo 2 para competir'),
        value: size,
        min: 2,
        max: maxSize,
        onChanged: onSize,
      ),
      const SizedBox(height: 8),
      Text(
        context.tr('Puntaje del equipo: promedio de sus miembros + bono de {n} puntos cada día que todos responden.').replaceAll('{n}', '$bonus'),
        style: TextStyle(fontSize: 12, height: 1.45, color: cs.onSurfaceVariant),
      ),
    ]);
  }
}
