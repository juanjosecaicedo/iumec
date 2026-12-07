import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_league.dart';
import 'challenge_game_card.dart';
import 'challenge_glyph.dart';

/// Badges earned and the one closest to its next level.
class ChallengeBadgesRow extends StatelessWidget {
  final ChallengeBadgesSummary badges;
  final VoidCallback onTap;

  const ChallengeBadgesRow({super.key, required this.badges, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final next = badges.nextName == null
        ? null
        : context
            .tr('{name} {level} a {n}')
            .replaceAll('{name}', badges.nextName!)
            .replaceAll('{level}', _roman(badges.nextLevel ?? 1))
            .replaceAll('{n}', '${badges.nextRemaining ?? 0}');

    return ChallengeGameCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: cs.surfaceContainer,
            child: ChallengeGlyph(ChallengeGlyphKind.medal, size: 22, color: cs.onSurface),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('Insignias'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                Text(
                  [context.tr('{n} ganadas').replaceAll('{n}', '${badges.earned}'), if (next != null) next].join(' · '),
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
        ],
      ),
    );
  }

  static String _roman(int level) => const ['I', 'II', 'III', 'IV', 'V'][(level - 1).clamp(0, 4)];
}
