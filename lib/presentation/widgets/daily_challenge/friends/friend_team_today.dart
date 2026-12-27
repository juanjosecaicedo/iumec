import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../games/stage/game_note.dart';
import '../../games/stage/game_panel_title.dart';
import 'friend_labels.dart';
import 'friend_teammate_row.dart';

/// The member's team today: who answered and the bonus at stake.
class FriendTeamToday extends StatelessWidget {
  final FriendTeam team;
  final int bonus;
  final bool canNudge;

  /// How far the first place is, or that it is theirs.
  final String hint;

  const FriendTeamToday({super.key, required this.team, required this.bonus, required this.canNudge, required this.hint});

  @override
  Widget build(BuildContext context) {
    final n = team.members.length;
    final done = team.members.where((m) => m.answeredToday).length;
    final words = {'n': n, 'team': team.name, 'b': bonus};
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      GamePanelTitle(context.tr('Tu equipo hoy'), note: FriendLabels.t(context, '{a} de {n} respondieron', {'a': done, 'n': n}), strongNote: true),
      const SizedBox(height: 8),
      for (final m in team.members) FriendTeammateRow(player: m, canNudge: canNudge),
      const SizedBox(height: 8),
      GameNote(
        FriendLabels.t(context, done == n ? '¡Respondieron todos! {team} suma +{b} de bono.' : 'Si los {n} responden hoy, {team} suma +{b} de bono.', words),
        detail: hint,
      ),
    ]);
  }
}
