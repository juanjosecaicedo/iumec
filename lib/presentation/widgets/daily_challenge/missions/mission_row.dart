import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../../domain/entities/daily_challenge_progress.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../../games/stage/game_bar.dart';

/// One mission in its own color: how far it is, what it gives and its bar.
class MissionRow extends StatelessWidget {
  final ChallengeMission mission;

  const MissionRow({super.key, required this.mission});

  /// Tones of [LuminaFaithDesignSystem.wordTones] by what the mission asks.
  static const _tones = {'early': 1, 'combo': 5, 'answer': 4, 'correct': 3, 'perfect_day': 2, 'practice': 1, 'passages': 5, 'perfect_passage': 2, 'days': 3, 'weekly_correct': 3};

  static const _hints = {
    'early': 'Empieza el día en la Palabra',
    'combo': 'Sin fallar entre una y otra',
    'answer': 'Las preguntas de hoy',
    'correct': 'Las preguntas de hoy',
    'perfect_day': 'Sin fallar ninguna',
    'practice': 'En los retos anteriores',
    'passages': 'Completa los espacios',
    'perfect_passage': 'Todas las palabras bien',
    'days': 'Cualquier pregunta del día cuenta',
    'weekly_correct': 'Cuentan las de toda la semana',
  };

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    final m = mission;
    final tone = LuminaFaithDesignSystem.wordTone(_tones[m.metric] ?? 4);
    final hint = _hints[m.metric];
    final reward = [
      if (m.rewardPoints > 0) '+${m.rewardPoints}',
      if (m.rewardFreeze) context.tr('protector'),
    ].join(' · ');

    return Row(children: [
      GameAnimated(
        GameMove.pop,
        play: m.completed,
        child: Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: tone, borderRadius: BorderRadius.circular(14)),
          child: m.completed
              ? const Icon(Icons.check_rounded, size: 27, color: Colors.white)
              : Text('${m.progress}/${m.goal}', textScaler: TextScaler.noScaling, style: GamePalette.text(m.goal > 9 ? 12 : 14, weight: FontWeight.w700, color: Colors.white)),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(m.title, style: GamePalette.text(15, weight: FontWeight.w700, color: c.ink))),
            const SizedBox(width: 8),
            Text(
              m.completed ? context.tr('Lista') : reward,
              style: GamePalette.text(13, weight: FontWeight.w700, color: m.completed ? c.accent : c.muted),
            ),
          ]),
          if (hint != null) ...[const SizedBox(height: 1), Text(context.tr(hint), style: GamePalette.text(13, color: c.muted))],
          const SizedBox(height: 6),
          GameBar(value: m.completed ? 1 : m.ratio, least: .04, color: tone, track: c.soft),
        ]),
      ),
    ]);
  }
}
