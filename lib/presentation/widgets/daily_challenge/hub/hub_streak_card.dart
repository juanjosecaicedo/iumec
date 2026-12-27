import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import '../../games/art/emblem_art.dart';
import '../../games/art/game_svg.dart';
import '../../games/stage/game_bar.dart';
import '../motion/challenge_count_up.dart';
import '../play/challenge_flame.dart';
import 'hub_card.dart';
import 'hub_week.dart';

/// The streak at night: the flame, the last week, the shields left and how
/// far the next milestone is.
class HubStreakCard extends StatelessWidget {
  final ChallengeStreakInfo streak;
  final VoidCallback onTap;

  const HubStreakCard({super.key, required this.streak, required this.onTap});

  String _hint(BuildContext context) {
    if (!streak.answeredToday) {
      return streak.current == 0
          ? context.tr('Responde hoy y empieza tu racha')
          : context.tr('Termina hoy y llega a {n}').replaceAll('{n}', '${streak.current + 1}');
    }
    if (streak.current >= streak.best) return context.tr('Es tu mejor racha');
    return '${context.tr('Mejor racha')}: ${streak.best}';
  }

  @override
  Widget build(BuildContext context) {
    final next = streak.nextMilestoneDays;
    final days = context.tr(streak.current == 1 ? 'día de racha' : 'días de racha');
    return HubCard(
      color: GamePalette.night,
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          ChallengeFlame(size: 58, lit: streak.current > 0),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ChallengeCountUp(value: streak.current, suffix: ' $days', style: GamePalette.title(22, color: Colors.white)),
              Text(_hint(context), style: GamePalette.text(13, color: Colors.white)),
            ]),
          ),
          if (streak.freezesEnabled)
            Semantics(
              label: context.tr('{n} protectores').replaceAll('{n}', '${streak.freezes}'),
              excludeSemantics: true,
              child: Row(children: [
                const GameSvg(plainShield, viewBox: shieldGrid, width: 20, height: 23),
                const SizedBox(width: 4),
                Text('${streak.freezes}', style: GamePalette.text(15, weight: FontWeight.w800, color: Colors.white)),
              ]),
            ),
        ]),
        const SizedBox(height: 12),
        HubWeek(days: streak.week),
        if (next != null && next > 0) ...[
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: Text(context.tr('Próximo hito: {n} días').replaceAll('{n}', '$next'), style: GamePalette.text(13, color: Colors.white)),
            ),
            Text(
              context.tr('Faltan {n}').replaceAll('{n}', '${streak.nextMilestoneRemaining ?? next - streak.current}'),
              style: GamePalette.text(13, weight: FontWeight.w700, color: Colors.white),
            ),
          ]),
          const SizedBox(height: 6),
          GameBar(value: streak.current / next, color: LuminaFaithDesignSystem.flameOuter, track: GamePalette.nightTrack),
        ],
      ]),
    );
  }
}
