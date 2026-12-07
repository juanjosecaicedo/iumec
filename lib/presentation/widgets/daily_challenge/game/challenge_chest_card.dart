import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import 'challenge_game_card.dart';
import 'challenge_glyph.dart';

/// The daily chest: opens with extra points once every mission of the day is done.
class ChallengeChestCard extends StatelessWidget {
  final ChallengeMissions missions;

  const ChallengeChestCard({super.key, required this.missions});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final opened = missions.chestOpened;

    return ChallengeGameCard(
      highlighted: opened,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: opened ? cs.primaryContainer : cs.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: ChallengeGlyph(ChallengeGlyphKind.gift, size: 28, color: opened ? cs.primary : cs.onSurface),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('Cofre del día'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(
                  opened
                      ? context.tr('¡Abierto! Ganaste +{n} pts').replaceAll('{n}', '${missions.chestPoints}')
                      : context.tr('Completa las misiones de hoy para abrirlo · +{n} pts').replaceAll('{n}', '${missions.chestPoints}'),
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (var i = 0; i < missions.chestTotal; i++) ...[
                      if (i > 0) const SizedBox(width: 4),
                      Expanded(
                        child: Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: i < missions.chestCompleted ? cs.primary : cs.outlineVariant,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
