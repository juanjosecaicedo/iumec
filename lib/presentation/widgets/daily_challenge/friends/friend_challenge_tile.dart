import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../game/challenge_game_card.dart';
import 'friend_cover.dart';
import 'friend_labels.dart';

/// One of the member's challenges: cover, name, format and where it stands.
class FriendChallengeTile extends StatelessWidget {
  final FriendChallengeSummary challenge;
  final VoidCallback onTap;

  const FriendChallengeTile({super.key, required this.challenge, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final c = challenge;
    final live = c.stage == FriendStage.active;
    final forming = c.stage == FriendStage.lobby || c.stage == FriendStage.pending;

    return ChallengeGameCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        FriendCover(cover: c.cover),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
            Text(FriendLabels.meta(context, c), style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: live ? cs.primaryContainer : cs.surfaceContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                FriendLabels.status(context, c),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: live ? cs.primary : (forming ? cs.onSurface : cs.onSurfaceVariant),
                ),
              ),
            ),
          ]),
        ),
        Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
      ]),
    );
  }
}
