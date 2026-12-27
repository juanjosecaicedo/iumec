import 'package:material_ui/material_ui.dart';
import '../../../../core/game_audio/game_sound.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../games/game_feel.dart';
import 'friend_invite_plan.dart';
import 'friend_invite_search.dart';
import 'friend_labels.dart';
import 'friend_segments.dart';

/// Teammates or rival captains: which ones, and the search to find them.
class FriendInvitePanel extends StatelessWidget {
  final FriendInvitePlan plan;
  final bool rivals;
  final Color tone;
  final ValueChanged<bool> onSide;
  final VoidCallback onChanged;

  const FriendInvitePanel({super.key, required this.plan, required this.rivals, required this.tone, required this.onSide, required this.onChanged});

  void _toggle(BuildContext context, FriendCandidate c) {
    final picked = rivals ? plan.rivals : plan.team;
    if (picked.remove(c.memberId) != null) {
      GameFeel.solo(GameSound.tap);
    } else if (!rivals && plan.full) {
      GameFeel.solo(GameSound.miss);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(FriendLabels.t(context, 'Ya no cabe nadie más: el máximo es {n}.', {'n': plan.limit}))));
      return;
    } else {
      picked[c.memberId] = c.name;
      GameFeel.solo(GameSound.snap);
      GameFeel.light();
    }
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final help = rivals
        ? context.tr('Cada capitán que acepte arma su propio equipo. Necesitas al menos 1 equipo rival.')
        : FriendLabels.t(context, plan.isTeams ? 'Busca a quien quieras sumar a tu equipo. Hasta {n} por equipo.' : 'Invita a quienes van a competir. Hasta {n} personas.', {'n': plan.limit});

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (plan.canTeam && plan.canRivals) ...[
        FriendSegments(tone: tone, labels: const ['A mi equipo', 'Capitanes rivales'], selected: rivals ? 1 : 0, onSelect: (i) => onSide(i == 1)),
        const SizedBox(height: 12),
      ],
      Text(help, style: GamePalette.text(14, height: 20 / 14, color: c.muted)),
      const SizedBox(height: 12),
      FriendInviteSearch(
        network: plan.network,
        selected: (rivals ? plan.rivals : plan.team).keys.toSet(),
        exclude: (rivals ? plan.team : plan.rivals).keys.toSet(),
        excludeLabel: context.tr(rivals ? 'Ya está en tu equipo' : 'Ya es capitán rival'),
        tone: tone,
        inviteLabel: context.tr(rivals ? 'Retar' : 'Invitar'),
        onToggle: (candidate) => _toggle(context, candidate),
      ),
      const SizedBox(height: 12),
      Text(
        context.tr('Solo se ven el nombre, la inicial del apellido y la iglesia. Quien se ocultó del ranking no sale.'),
        style: GamePalette.text(13, height: 18 / 13, color: c.muted),
      ),
    ]);
  }
}
