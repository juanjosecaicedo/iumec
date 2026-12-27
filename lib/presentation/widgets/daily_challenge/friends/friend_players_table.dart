import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../games/stage/game_list_row.dart';
import 'friend_avatar.dart';
import 'friend_nudge_button.dart';

/// Everyone by points. While it runs, who answered today and the nudge; at
/// the end ([last]), their church.
class FriendPlayersTable extends StatelessWidget {
  final FriendChallengeDetail detail;
  final bool last;

  const FriendPlayersTable({super.key, required this.detail, this.last = false});

  String? _detail(BuildContext context, FriendPlayer p) {
    if (last) return p.church;
    if (p.answeredToday) return context.tr(p.isMe ? 'Ya respondiste hoy' : 'Ya respondió hoy');
    return context.tr(p.isMe ? 'Aún no respondes hoy' : 'Aún no responde hoy');
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final (i, p) in detail.players.indexed)
          GameListRow(
            place: '${p.rank ?? i + 1}',
            leading: FriendAvatar(id: p.memberId, name: p.name, isMe: p.isMe, size: 38),
            title: p.isMe ? context.tr('Tú') : p.name,
            detail: _detail(context, p),
            value: '${p.points}',
            mine: p.isMe ? LuminaFaithDesignSystem.friendCover(detail.summary.cover) : null,
            action: !last && !p.isMe && !p.answeredToday && (detail.can.nudge || p.nudged) ? FriendNudgeButton(player: p, enabled: detail.can.nudge) : null,
          ),
      ]);
}
