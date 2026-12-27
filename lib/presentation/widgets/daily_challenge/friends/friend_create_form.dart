import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../games/stage/game_button.dart';
import 'friend_cover_picker.dart';
import 'friend_create_choices.dart';
import 'friend_create_team_section.dart';
import 'friend_create_values.dart';
import 'friend_dates_field.dart';
import 'friend_input.dart';
import 'friend_length_validator.dart';

/// Everything a new challenge needs before inviting.
class FriendCreateForm extends StatelessWidget {
  final FriendCreateValues values;
  final FriendRules rules;
  final Color tone;
  final VoidCallback onNext;

  const FriendCreateForm({super.key, required this.values, required this.rules, required this.tone, required this.onNext});

  @override
  Widget build(BuildContext context) {
    final v = values;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Transform.translate(offset: const Offset(0, -10), child: FriendLabel(context.tr('Nombre del reto'))),
      TextFormField(
        controller: v.name,
        maxLength: 60,
        textInputAction: TextInputAction.done,
        validator: (text) => friendLengthError(context, text, 3, 60),
        decoration: friendInput(context, context.tr('Ej.: Duelo de Adviento'), focus: tone),
      ),
      FriendLabel(context.tr('Portada')),
      FriendCoverPicker(value: v.cover, onChanged: v.setCover),
      FriendCreateChoices(
        tone: tone,
        isTeams: v.teams,
        network: v.network,
        networkAllowed: rules.network,
        onTeams: v.setTeams,
        onNetwork: v.setNetwork,
      ),
      FriendLabel(context.tr('Duración')),
      FriendDatesField(tone: tone, start: v.start, end: v.end, minDays: rules.minDays, maxDays: rules.maxDays, onChanged: v.setDates),
      FriendCreateTeamSection(
        tone: tone,
        isTeams: v.teams,
        teamName: v.team,
        size: v.size.clamp(2, rules.teamMax),
        maxSize: rules.teamMax,
        players: v.players.clamp(3, rules.soloMax),
        maxPlayers: rules.soloMax,
        bonus: rules.bonus,
        onSize: v.setSize,
        onPlayers: v.setPlayers,
        validator: (text) => friendLengthError(context, text, 2, 40),
      ),
      const SizedBox(height: 20),
      GameButton(
        label: context.tr('Siguiente: invitar'),
        color: tone,
        textColor: Colors.white,
        height: 58,
        radius: 18,
        fontSize: 17,
        weight: FontWeight.w800,
        onPressed: onNext,
      ),
    ]);
  }
}
