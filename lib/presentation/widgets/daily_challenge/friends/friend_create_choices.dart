import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import 'friend_choice_art.dart';
import 'friend_choice_card.dart';
import 'friend_input.dart';

/// Format (teams or everyone on their own) and who can play (church or network).
class FriendCreateChoices extends StatelessWidget {
  final Color tone;
  final bool isTeams;
  final bool network;
  final bool networkAllowed;
  final ValueChanged<bool> onTeams;
  final ValueChanged<bool> onNetwork;

  const FriendCreateChoices({
    super.key,
    required this.tone,
    required this.isTeams,
    required this.network,
    required this.networkAllowed,
    required this.onTeams,
    required this.onNetwork,
  });

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        FriendLabel(context.tr('Formato')),
        FriendChoicePair(
          FriendChoiceCard(
            picture: FriendChoiceArt.teams,
            title: context.tr('Equipos contra equipos'),
            subtitle: context.tr('Tú armas el tuyo e invitas a otros capitanes.'),
            tone: tone,
            selected: isTeams,
            onTap: () => onTeams(true),
          ),
          FriendChoiceCard(
            picture: FriendChoiceArt.everyone,
            title: context.tr('Todos contra todos'),
            subtitle: context.tr('Cada persona compite por su cuenta.'),
            tone: tone,
            selected: !isTeams,
            onTap: () => onTeams(false),
          ),
        ),
        FriendLabel(context.tr('¿Quiénes pueden jugar?')),
        FriendChoicePair(
          FriendChoiceCard(
            picture: FriendChoiceArt.church,
            title: context.tr('Mi iglesia'),
            subtitle: context.tr('Solo miembros de tu iglesia'),
            tone: tone,
            selected: !network,
            onTap: () => onNetwork(false),
          ),
          FriendChoiceCard(
            picture: FriendChoiceArt.network,
            title: context.tr('Toda la red'),
            subtitle: context.tr('Miembros de cualquier iglesia'),
            tone: tone,
            selected: network,
            onTap: networkAllowed ? () => onNetwork(true) : null,
          ),
        ),
      ]);
}
