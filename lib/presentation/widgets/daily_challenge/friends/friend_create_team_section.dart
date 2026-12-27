import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../games/stage/game_note.dart';
import 'friend_input.dart';
import 'friend_labels.dart';
import 'friend_stepper_row.dart';

/// The member's team and its size, or how many can play on their own.
class FriendCreateTeamSection extends StatelessWidget {
  final Color tone;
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
    required this.tone,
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
    if (!isTeams) {
      return Padding(
        padding: const EdgeInsets.only(top: 20),
        child: FriendStepperRow(
          tone: tone,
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
      FriendLabel(context.tr('Nombre de tu equipo')),
      TextFormField(controller: teamName, maxLength: 40, validator: validator, decoration: friendInput(context, context.tr('Ej.: Los Levitas'), focus: tone)),
      const SizedBox(height: 10),
      FriendStepperRow(
        tone: tone,
        title: context.tr('Personas por equipo'),
        subtitle: context.tr('Mínimo 2 para competir'),
        value: size,
        min: 2,
        max: maxSize,
        onChanged: onSize,
      ),
      const SizedBox(height: 14),
      GameNote(FriendLabels.t(context, 'Puntaje del equipo: el promedio de sus miembros, más {n} puntos cada día que todos responden.', {'n': bonus})),
    ]);
  }
}
