import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import 'challenge_game_card.dart';

/// What else the answer earned: missions done, the chest, streak bonus, freezes.
class ChallengeRewardsList extends StatelessWidget {
  final List<ChallengeEvent> events;

  const ChallengeRewardsList({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final lines = [
      for (final e in events)
        if (_line(context, e) case final line?) line,
    ];
    if (lines.isEmpty) return const SizedBox.shrink();

    return ChallengeGameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(context.tr('También ganaste'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          for (final (IconData icon, String text, String? value) in lines)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(children: [
                Icon(icon, size: 20, color: cs.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
                if (value != null) Text(value, style: TextStyle(fontWeight: FontWeight.w700, color: cs.primary)),
              ]),
            ),
        ],
      ),
    );
  }

  (IconData, String, String?)? _line(BuildContext context, ChallengeEvent e) => switch (e.type) {
        ChallengeEvent.missionCompleted => (Icons.flag_rounded, e.title ?? context.tr('Misión completada'), '+${e.points ?? 0}'),
        ChallengeEvent.chestOpened => (Icons.redeem_rounded, context.tr('Cofre del día'), '+${e.points ?? 0}'),
        ChallengeEvent.streakBonus => (Icons.local_fire_department_rounded, context.tr('Bonus de racha'), '+${e.points ?? 0}'),
        ChallengeEvent.freezeEarned => (Icons.shield_outlined, context.tr('Ganaste un protector de racha'), null),
        ChallengeEvent.freezeConverted => (Icons.shield_outlined, context.tr('Protector convertido en puntos'), '+${e.points ?? 0}'),
        _ => null,
      };
}
