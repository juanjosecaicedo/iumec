import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import '../motion/challenge_count_up.dart';
import 'challenge_game_card.dart';
import 'challenge_week_strip.dart';
import '../play/challenge_flame.dart';

/// The streak at a glance: days in a row, the last week, freezes and how far
/// the next milestone is.
class ChallengeStreakCard extends StatelessWidget {
  final ChallengeStreakInfo streak;
  final VoidCallback onTap;

  const ChallengeStreakCard({super.key, required this.streak, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final next = streak.nextMilestoneDays;
    final remaining = streak.nextMilestoneRemaining ?? 0;
    final muted = TextStyle(fontSize: 13, color: cs.onSurfaceVariant);

    return ChallengeGameCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ChallengeFlame(size: 34, lit: streak.current > 0),
              const SizedBox(width: 10),
              Expanded(
                child: ChallengeCountUp(
                  value: streak.current,
                  suffix: ' ${context.tr('días de racha')}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ),
              if (streak.freezesEnabled) ...[
                Icon(Icons.shield_outlined, size: 18, color: cs.onSurface),
                const SizedBox(width: 4),
                Text(
                  '${streak.freezes}/${streak.freezesMax}',
                  semanticsLabel: context.tr('{n} protectores').replaceAll('{n}', '${streak.freezes}'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ],
          ),
          Text('${context.tr('Mejor racha')}: ${streak.best}', style: muted),
          const SizedBox(height: 14),
          ChallengeWeekStrip(days: streak.week),
          if (next != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr('Próximo hito: {n} días').replaceAll('{n}', '$next'),
                    style: muted,
                  ),
                ),
                Text(
                  context.tr('Faltan {n}').replaceAll('{n}', '$remaining'),
                  style: muted,
                ),
              ],
            ),
            const SizedBox(height: 6),
            ChallengeBar(value: next == 0 ? 0 : streak.current / next, active: true),
          ],
        ],
      ),
    );
  }
}
