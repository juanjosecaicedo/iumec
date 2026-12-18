import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/member_settings.dart';

/// What other members can see about this member.
class MemberPrivacySwitches extends StatelessWidget {
  final MemberPreferences preferences;
  final ValueChanged<MemberPreferences> onChanged;

  const MemberPrivacySwitches({
    super.key,
    required this.preferences,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SwitchListTile(
          title: Text(context.tr('Mostrar mi cumpleaños en comunidad')),
          value: preferences.showBirthdayInCommunity,
          onChanged: (v) =>
              onChanged(preferences.copyWith(showBirthdayInCommunity: v)),
        ),
        SwitchListTile(
          title: Text(context.tr('Aparecer en el ranking del reto diario')),
          subtitle: Text(context.tr('Solo se muestra tu nombre y la inicial del apellido.')),
          value: preferences.showInChallengeRanking,
          onChanged: (v) =>
              onChanged(preferences.copyWith(showInChallengeRanking: v)),
        ),
        SwitchListTile(
          title: Text(context.tr('Recibir mensajes directos')),
          subtitle: Text(
            context.tr('Otros miembros pueden escribirte de forma privada en el chat.'),
          ),
          value: preferences.acceptDirectMessages,
          onChanged: (v) =>
              onChanged(preferences.copyWith(acceptDirectMessages: v)),
        ),
      ],
    );
  }
}
