import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import 'challenge_game_card.dart';

/// How many streak freezes the member holds and how they work.
class ChallengeFreezesCard extends StatelessWidget {
  final ChallengeStreakInfo streak;

  const ChallengeFreezesCard({super.key, required this.streak});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final used = streak.lastFreezeUsedOn;

    return ChallengeGameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(radius: 22, backgroundColor: cs.surfaceContainer, child: Icon(Icons.shield_outlined, color: cs.onSurface)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('Protectores de racha'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    Text(
                      context
                          .tr('Tienes {n} de {max}')
                          .replaceAll('{n}', '${streak.freezes}')
                          .replaceAll('{max}', '${streak.freezesMax}'),
                      style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            context
                .tr('Si un día no alcanzas a responder, un protector se usa solo y tu racha sigue viva. Ganas uno cada {n} días de racha y con algunas misiones.')
                .replaceAll('{n}', '${streak.freezeEvery}'),
            style: const TextStyle(fontSize: 14, height: 1.45),
          ),
          if (used != null) ...[
            const SizedBox(height: 8),
            Text(
              context.tr('Último uso: {date}').replaceAll('{date}', MaterialLocalizations.of(context).formatFullDate(used)),
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}
