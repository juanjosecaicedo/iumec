import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/daily_challenge_league.dart';
import '../league/challenge_league_emblem.dart';
import 'challenge_game_card.dart';
import 'challenge_glyph.dart';

/// A badge with its level and the progress to the next one.
class ChallengeBadgeTile extends StatelessWidget {
  final ChallengeBadge badge;

  const ChallengeBadgeTile({super.key, required this.badge});

  static const _roman = ['I', 'II', 'III', 'IV', 'V'];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final earned = badge.earned;
    final progress = badge.nextThreshold == null ? '${badge.value}' : '${badge.value}/${badge.nextThreshold}';

    return ChallengeGameCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          SizedBox(
            width: 58,
            height: 58,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: earned ? cs.primaryContainer : cs.surfaceContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  // «Ascenso» shows the emblem of the highest division reached (level I is division 2).
                  child: badge.badge == 'league' && earned
                      ? ChallengeLeagueEmblem(level: badge.level + 1, size: 40)
                      : ChallengeGlyph(ChallengeGlyphKind.medal, size: 26, color: earned ? cs.primary : cs.onSurfaceVariant),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 22),
                    height: 22,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: earned ? cs.primary : cs.outlineVariant,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: cs.surface, width: 2),
                    ),
                    child: Text(
                      earned ? _roman[(badge.level - 1).clamp(0, 4)] : '—',
                      style: TextStyle(fontSize: 11, height: 1, fontWeight: FontWeight.w800, color: earned ? cs.onPrimary : cs.onSurface),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: Text(badge.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700))),
                  Text(progress, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                ]),
                const SizedBox(height: 2),
                Text(badge.description, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
                const SizedBox(height: 8),
                ChallengeBar(value: badge.ratio),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
