import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import '../../games/stage/game_bar.dart';
import '../../games/stage/game_panel_title.dart';

/// The milestones of the streak: those reached, the next one with its bar and
/// the ones still far away.
class StreakMilestones extends StatelessWidget {
  final ChallengeStreakInfo streak;

  const StreakMilestones({super.key, required this.streak});

  static const _names = {7: 'Una semana fiel', 14: 'Dos semanas', 30: 'Un mes constante', 100: 'Cien días', 365: 'Un año en la Palabra'};

  @override
  Widget build(BuildContext context) {
    final next = streak.milestones.where((m) => !m.reached).firstOrNull;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      GamePanelTitle(context.tr('Hitos')),
      for (final m in streak.milestones) Padding(padding: const EdgeInsets.only(top: 12), child: _row(context, m, m == next)),
    ]);
  }

  Widget _row(BuildContext context, ChallengeMilestone m, bool next) {
    final c = GamePalette.of(context);
    final (Color fill, Color ink) = m.reached
        ? (GamePalette.streakDay, Colors.white)
        : next
            ? (GamePalette.streakNext, GamePalette.streakNextInk)
            : (c.soft, c.muted);
    final name = _names[m.days];
    final shield = streak.freezesEnabled && streak.freezeEvery > 0 && m.days % streak.freezeEvery == 0;
    final gift = shield ? context.tr('1 protector') : null;
    final days = context.tr('{n} días seguidos').replaceAll('{n}', '${m.days}');
    final state = m.reached
        ? context.tr('Logrado')
        : next
            ? context.tr('Faltan {n}').replaceAll('{n}', '${(m.days - streak.current).clamp(0, m.days)}')
            : null;

    return Row(children: [
      Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
        child: Text('${m.days}', textScaler: TextScaler.noScaling, style: GamePalette.text(16, weight: FontWeight.w800, color: ink)),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name == null ? days : context.tr(name), style: GamePalette.text(15, weight: FontWeight.w700, color: c.ink)),
          if (name != null || gift != null)
            Text([if (name != null) days, ?gift].join(' · '), style: GamePalette.text(13, color: c.muted)),
          if (next) ...[
            const SizedBox(height: 6),
            GameBar(value: m.days == 0 ? 0 : streak.current / m.days, color: LuminaFaithDesignSystem.flameOuter, track: c.soft),
          ],
        ]),
      ),
      if (state != null) ...[
        const SizedBox(width: 12),
        Text(state, style: GamePalette.text(13, weight: FontWeight.w700, color: m.reached ? c.accent : c.muted)),
      ],
    ]);
  }
}
