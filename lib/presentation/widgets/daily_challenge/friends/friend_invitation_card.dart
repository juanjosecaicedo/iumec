import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../challenge_labels.dart';
import 'friend_cover.dart';
import 'friend_labels.dart';

/// A pending invitation on top of the list, in the color of its cover.
class FriendInvitationCard extends StatelessWidget {
  final FriendChallengeSummary invitation;
  final VoidCallback onOpen;
  final VoidCallback? onDecline;

  const FriendInvitationCard({super.key, required this.invitation, required this.onOpen, required this.onDecline});

  @override
  Widget build(BuildContext context) {
    final i = invitation;
    final text = i.asCaptain
        ? '{who} te reta a capitanear un equipo · empieza el {date}'
        : i.isTeams
            ? '{who} te invita a su equipo {team} · empieza el {date}'
            : '{who} te invita · empieza el {date}';
    ButtonStyle style(Color fill, Color ink) => FilledButton.styleFrom(
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          backgroundColor: fill,
          foregroundColor: ink,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: GamePalette.text(16, weight: FontWeight.w700),
        );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: LuminaFaithDesignSystem.friendCover(i.cover), borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          GameAnimated(GameMove.jig, child: FriendCoverTile(cover: i.cover, size: 62, light: true)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.tr('Invitación nueva'), style: GamePalette.text(13, weight: FontWeight.w700, color: GamePalette.goldPale)),
              Text(i.name, style: GamePalette.title(20, height: 1.2, color: Colors.white)),
              const SizedBox(height: 2),
              Text(
                FriendLabels.t(context, text, {'who': i.invitedBy ?? '', 'team': i.teamName ?? '', 'date': ChallengeLabels.monthDay(context, i.startsOn)}),
                style: GamePalette.text(14, height: 19 / 14, color: Colors.white),
              ),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: FilledButton(onPressed: onOpen, style: style(Colors.white, GamePalette.inkOnWhite), child: Text(context.tr('Ver invitación')))),
          const SizedBox(width: 8),
          FilledButton(onPressed: onDecline, style: style(GamePalette.cover(i.cover).deep, Colors.white), child: Text(context.tr('No, gracias'))),
        ]),
      ]),
    );
  }
}
