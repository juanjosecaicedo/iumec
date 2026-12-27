import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../games/stage/game_note.dart';
import 'friend_answer_today_button.dart';
import 'friend_labels.dart';
import 'friend_layout.dart';
import 'friend_players_table.dart';
import 'friend_podium.dart';

/// Everyone against everyone while it runs: the podium and the table.
class FriendLiveSoloView extends StatelessWidget {
  final FriendChallengeDetail detail;

  const FriendLiveSoloView({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final d = detail;
    final rank = d.me.rank;
    final hint = rank == 1
        ? context.tr('¡Vas en el primer lugar!')
        : FriendLabels.t(context, rank == 2 ? 'Estás a {p} puntos del primer lugar' : 'Estás a {p} puntos del puesto {r}',
            {'p': FriendLabels.points(d.me.gap ?? 0), 'r': (rank ?? 2) - 1});

    return FriendLayout(
      detail: d,
      height: 344,
      scene: (wide) => FriendPodium(
        detail: d,
        wide: wide,
        caption: FriendLabels.t(context, 'Todos contra todos · día {d} de {n}', {'d': d.summary.dayNumber ?? 1, 'n': d.summary.days}),
      ),
      panel: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (rank != null) ...[GameNote(hint, good: true), const SizedBox(height: 12)],
        FriendPlayersTable(detail: d),
        FriendAnswerTodayButton(tone: LuminaFaithDesignSystem.friendCover(d.summary.cover), padding: const EdgeInsets.only(top: 7)),
      ]),
    );
  }
}
