import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import 'challenge_game_card.dart';
import 'challenge_mission_tile.dart';

/// Today's missions in short, with how close the chest is.
class ChallengeMissionsCard extends StatelessWidget {
  final ChallengeMissions missions;
  final VoidCallback onTap;

  const ChallengeMissionsCard({super.key, required this.missions, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final chest = missions.chestOpened
        ? context.tr('Cofre abierto')
        : context
            .tr('{done} de {total} · cofre +{points}')
            .replaceAll('{done}', '${missions.chestCompleted}')
            .replaceAll('{total}', '${missions.chestTotal}')
            .replaceAll('{points}', '${missions.chestPoints}');

    return ChallengeGameCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(context.tr('Misiones de hoy'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              ),
              Text(chest, style: TextStyle(fontSize: 13, color: missions.chestOpened ? cs.primary : cs.onSurfaceVariant)),
            ],
          ),
          for (final mission in missions.daily) ...[
            const SizedBox(height: 12),
            ChallengeMissionTile(mission: mission, dense: true),
          ],
        ],
      ),
    );
  }
}
