import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import 'challenge_game_card.dart';
import 'challenge_glyph.dart';
import 'challenge_reward_line.dart';

/// What else the answer earned: missions done, the chest, streak bonus, freezes,
/// each one stamped in turn.
class ChallengeRewardsList extends StatelessWidget {
  final List<ChallengeEvent> events;

  const ChallengeRewardsList({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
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
          for (final (i, (ChallengeGlyphKind icon, String text, String? value)) in lines.indexed)
            ChallengeRewardLine(
              glyph: icon,
              text: text,
              value: value,
              // After the verdict has landed, one reward after another.
              delay: Duration(milliseconds: 1100 + i * 320),
            ),
        ],
      ),
    );
  }

  (ChallengeGlyphKind, String, String?)? _line(BuildContext context, ChallengeEvent e) => switch (e.type) {
        ChallengeEvent.missionCompleted => (ChallengeGlyphKind.flag, e.title ?? context.tr('Misión completada'), '+${e.points ?? 0}'),
        ChallengeEvent.chestOpened => (ChallengeGlyphKind.gift, context.tr('Cofre del día'), '+${e.points ?? 0}'),
        ChallengeEvent.streakBonus => (ChallengeGlyphKind.flame, context.tr('Bonus de racha'), '+${e.points ?? 0}'),
        ChallengeEvent.freezeEarned => (ChallengeGlyphKind.shield, context.tr('Ganaste un protector de racha'), null),
        ChallengeEvent.freezeConverted => (ChallengeGlyphKind.shield, context.tr('Protector convertido en puntos'), '+${e.points ?? 0}'),
        _ => null,
      };
}
