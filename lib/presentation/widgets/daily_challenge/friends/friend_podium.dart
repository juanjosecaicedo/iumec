import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../../providers/member_session_provider.dart';
import '../../games/stage/game_fit.dart';
import '../../ranking/rank_models.dart';
import '../../ranking/rank_podium.dart';
import '../../ranking/rank_skin.dart';
import 'friend_labels.dart';

/// The first three of everyone against everyone, on the podium of the
/// rankings in the color of the cover.
class FriendPodium extends StatelessWidget {
  final FriendChallengeDetail detail;
  final String caption;
  final bool wide;

  const FriendPodium({super.key, required this.detail, required this.caption, required this.wide});

  @override
  Widget build(BuildContext context) {
    final me = context.watch<MemberSessionProvider>().profile;
    final tones = GamePalette.cover(detail.summary.cover);
    // One person on each step, also when two are tied.
    final podium = [
      for (final (i, p) in detail.players.take(3).indexed)
        RankEntry(rank: i + 1, name: p.name, initials: FriendLabels.initials(p.name), url: p.isMe ? me?.avatarUrl : null, value: p.points, isMe: p.isMe),
    ];
    final view = GameFit(
      alignment: Alignment.bottomCenter,
      width: wide ? 460 : 350,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(caption, textAlign: TextAlign.center, style: GamePalette.text(wide ? 17 : 14, weight: FontWeight.w700, color: Colors.white)),
        SizedBox(height: wide ? 24 : 6),
        RankPodium(
          skin: RankSkin.challenge,
          podium: podium,
          playId: detail.summary.id,
          scale: wide ? 1.3 : 1,
          dress: (front: tones.front, side: tones.side),
        ),
      ]),
    );
    // Side by side it stands on the lower edge of the screen.
    return wide ? Transform.translate(offset: const Offset(0, 24), child: view) : view;
  }
}
