import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../games/stage/game_list_row.dart';
import '../../games/stage/game_panel_title.dart';
import 'friend_labels.dart';

/// The teams by score, with their average and bonus. At the end ([last]) it
/// tells the days everyone answered instead of who did today.
class FriendTeamsTable extends StatelessWidget {
  final FriendChallengeDetail detail;
  final bool last;

  const FriendTeamsTable({super.key, required this.detail, this.last = false});

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        GamePanelTitle(context.tr(last ? 'Tabla final' : 'Clasificación')),
        const SizedBox(height: 12),
        for (final t in detail.teams)
          GameListRow(
            place: t.disqualified ? '–' : '${t.rank}',
            title: t.isMine ? '${t.name} · ${context.tr('tu equipo')}' : t.name,
            detail: t.disqualified
                ? context.tr('No compite: le faltó gente')
                : last
                    ? FriendLabels.t(context, '{n} personas · {f} días completos', {'n': t.members.length, 'f': t.fullDays})
                    : FriendLabels.t(context, '{a} de {n} respondieron hoy', {'n': t.members.length, 'a': t.answeredToday}),
            value: t.disqualified ? '–' : FriendLabels.points(t.score),
            note: t.disqualified ? null : FriendLabels.t(context, '{avg} + {b} de bono', {'avg': FriendLabels.points(t.average), 'b': t.bonus}),
            mine: t.isMine && !t.disqualified ? LuminaFaithDesignSystem.friendCover(detail.summary.cover) : null,
            dimmed: t.disqualified,
          ),
      ]);
}
