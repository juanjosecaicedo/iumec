import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_league.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import 'badge_look.dart';
import 'badge_medal.dart';

/// The last badge won, large, on the blue stage; or what to do to win the
/// first one.
class BadgesScene extends StatelessWidget {
  final List<ChallengeBadge> badges;

  const BadgesScene({super.key, required this.badges});

  /// The one won last; without dates, the one with the highest level.
  static ChallengeBadge? lastOf(List<ChallengeBadge> badges) {
    final won = badges.where((b) => b.earned).toList()
      ..sort((a, b) {
        final x = a.earnedAt, y = b.earnedAt;
        if (x != null && y != null && x != y) return y.compareTo(x);
        return b.level.compareTo(a.level);
      });
    return won.firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    final last = lastOf(badges);
    final white = GamePalette.text(14, color: Colors.white);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        GameAnimated(
          GameMove.pop,
          child: Container(
            width: 128,
            height: 128,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: BadgeMedal(badge: last?.badge, width: 92, earned: last != null),
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(context.tr(last == null ? 'Tu primera insignia' : 'Tu última insignia'), style: GamePalette.text(13, color: Colors.white)),
              Text(
                last == null ? context.tr('Te espera') : '${last.name} ${BadgeLook.roman(last.level)}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GamePalette.title(24, height: 1.2, color: Colors.white),
              ),
              Text(
                last == null ? context.tr('Responde cada día y empieza a ganarlas') : last.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: white,
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
