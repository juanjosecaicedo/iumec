import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import 'friend_avatar.dart';
import 'friend_nudge_button.dart';

/// A teammate today: a green ring and a check once they answer; until then,
/// the nudge.
class FriendTeammateRow extends StatelessWidget {
  final FriendPlayer player;
  final bool canNudge;

  const FriendTeammateRow({super.key, required this.player, required this.canNudge});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final p = player;
    final state = p.answeredToday ? 'Ya respondió hoy' : (p.isMe ? 'Aún no respondes hoy' : 'Aún no responde hoy');
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(children: [
        GameAnimated(
          GameMove.hop,
          play: p.nudged,
          playId: p.nudged,
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(color: p.answeredToday ? c.right : c.line, shape: BoxShape.circle),
            child: FriendAvatar(id: p.memberId, name: p.name, isMe: p.isMe, ring: c.panel),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.isMe ? context.tr('Tú') : p.name, style: GamePalette.text(16, weight: FontWeight.w700, color: c.ink)),
            Text(context.tr(p.isMe && p.answeredToday ? 'Ya respondiste hoy' : state), style: GamePalette.text(13, color: c.muted)),
          ]),
        ),
        const SizedBox(width: 10),
        if (p.answeredToday)
          Icon(Icons.check_rounded, size: 26, color: c.accent)
        else if (!p.isMe)
          FriendNudgeButton(player: p, enabled: canNudge),
      ]),
    );
  }
}
