import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/friend_challenge.dart';
import '../../games/art/game_cup.dart';
import '../../games/stage/game_bar.dart';
import '../challenge_labels.dart';
import '../hub/hub_card.dart';
import 'friend_cover.dart';
import 'friend_labels.dart';

/// One of the member's challenges in the color of its cover: how far it is
/// and where they stand.
class FriendChallengeTile extends StatelessWidget {
  final FriendChallengeSummary challenge;
  final VoidCallback onTap;

  const FriendChallengeTile({super.key, required this.challenge, required this.onTap});

  String _meta(BuildContext context, FriendChallengeSummary c) {
    final when = switch (c.stage) {
      FriendStage.active => FriendLabels.t(context, 'día {d} de {n}', {'d': c.dayNumber ?? 1, 'n': c.days}),
      FriendStage.lobby => context.tr('por empezar'),
      FriendStage.pending => context.tr('Esperando aprobación'),
      FriendStage.finished => FriendLabels.t(context, 'terminó el {date}', {'date': ChallengeLabels.monthDay(context, c.endsOn)}),
      FriendStage.cancelled => context.tr('Cancelado'),
    };
    return '${context.tr(c.isTeams ? 'Equipos' : 'Todos contra todos')} · $when';
  }

  /// The large figure at the right and the word below it.
  (Widget, String)? _figure(BuildContext context, FriendChallengeSummary c) {
    Widget big(String text) => Text(text, style: GamePalette.title(24, height: 28 / 24, color: Colors.white));
    final days = c.daysToStart;
    return switch (c.stage) {
      FriendStage.finished when c.iWon => (const GameCup(size: 34), context.tr('ganaste')),
      FriendStage.finished when c.myRank != null => (big('${c.myRank}.º'), context.tr('quedaste')),
      FriendStage.active when c.myRank != null => (big('${c.myRank}.º'), context.tr('vas')),
      FriendStage.lobby when days != null => (big('$days'), context.tr(days == 1 ? 'día' : 'días')),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = challenge;
    final figure = _figure(context, c);
    return HubCard(
      color: LuminaFaithDesignSystem.friendCover(c.cover),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: onTap,
      child: Row(children: [
        FriendCoverTile(cover: c.cover),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(c.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: GamePalette.text(17, weight: FontWeight.w700, height: 22 / 17, color: Colors.white)),
            Text(_meta(context, c), style: GamePalette.text(13, color: Colors.white)),
            if (c.stage == FriendStage.active && c.days > 0) ...[
              const SizedBox(height: 7),
              GameBar(value: (c.dayNumber ?? 1) / c.days, height: 8, color: GamePalette.goldLight, track: GamePalette.cover(c.cover).deep),
            ],
          ]),
        ),
        if (figure != null) ...[
          const SizedBox(width: 14),
          Column(mainAxisSize: MainAxisSize.min, children: [
            figure.$1,
            Text(figure.$2, style: GamePalette.text(12, weight: FontWeight.w600, color: Colors.white)),
          ]),
        ],
      ]),
    );
  }
}
