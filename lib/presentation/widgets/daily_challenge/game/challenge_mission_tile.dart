import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import 'challenge_game_card.dart';

/// One mission: its goal, progress bar and reward.
class ChallengeMissionTile extends StatelessWidget {
  final ChallengeMission mission;
  final bool dense;

  const ChallengeMissionTile({super.key, required this.mission, this.dense = false});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final done = mission.completed;
    final reward = [
      if (mission.rewardPoints > 0) '+${mission.rewardPoints}',
      if (mission.rewardFreeze) context.tr('protector'),
    ].join(' · ');

    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? cs.primaryContainer : cs.surfaceContainer,
          ),
          child: done
              ? Icon(Icons.check_rounded, size: 16, color: cs.primary)
              : Icon(Icons.flag_outlined, size: 15, color: cs.onSurfaceVariant),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(mission.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                  Text(
                    done ? context.tr('Completada') : '${mission.progress}/${mission.goal}',
                    style: TextStyle(fontSize: 13, color: done ? cs.primary : cs.onSurfaceVariant, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ChallengeBar(value: mission.ratio, active: done),
              if (!dense && reward.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(reward, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
