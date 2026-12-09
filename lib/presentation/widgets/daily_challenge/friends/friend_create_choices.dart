import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import 'friend_choice_card.dart';

/// Format (teams or everyone on their own) and who can play (church or network).
class FriendCreateChoices extends StatelessWidget {
  final bool isTeams;
  final bool network;
  final bool networkAllowed;
  final ValueChanged<bool> onTeams;
  final ValueChanged<bool> onNetwork;

  const FriendCreateChoices({
    super.key,
    required this.isTeams,
    required this.network,
    required this.networkAllowed,
    required this.onTeams,
    required this.onNetwork,
  });

  @override
  Widget build(BuildContext context) {
    Widget label(String text) => Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 10),
          child: Text(context.tr(text), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      label('Formato'),
      FriendChoiceCard(
        title: context.tr('Equipos contra equipos'),
        subtitle: context.tr('Tú armas tu equipo e invitas a capitanes que arman los suyos.'),
        selected: isTeams,
        onTap: () => onTeams(true),
      ),
      const SizedBox(height: 10),
      FriendChoiceCard(
        title: context.tr('Todos contra todos'),
        subtitle: context.tr('Una minirliga: cada persona compite por su cuenta.'),
        selected: !isTeams,
        onTap: () => onTeams(false),
      ),
      label('¿Quiénes pueden jugar?'),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: FriendChoiceCard(
            title: context.tr('Mi iglesia'),
            subtitle: context.tr('Solo miembros de tu iglesia'),
            selected: !network,
            onTap: () => onNetwork(false),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FriendChoiceCard(
            title: context.tr('Toda la red'),
            subtitle: context.tr('Miembros de cualquier iglesia'),
            selected: network,
            onTap: networkAllowed ? () => onNetwork(true) : null,
          ),
        ),
      ]),
    ]);
  }
}
