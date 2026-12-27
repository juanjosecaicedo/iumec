import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../games/art/game_cup.dart';
import '../../games/art/game_flag.dart';
import '../../games/motion/game_animated.dart';
import '../../games/motion/game_move.dart';
import '../../games/stage/game_fit.dart';

/// Two flags and the cup, while the member has no challenges.
class FriendsEmptyScene extends StatelessWidget {
  const FriendsEmptyScene({super.key});

  @override
  Widget build(BuildContext context) => GameFit(
        width: 360,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
            GameFlag(color: GamePalette.podiumBlue, size: 74),
            SizedBox(width: 6),
            GameAnimated(GameMove.pop, child: GameCup(size: 108)),
            SizedBox(width: 6),
            GameFlag(color: GamePalette.podiumViolet, size: 74, flip: true),
          ]),
          const SizedBox(height: 12),
          Text(context.tr('Tu equipo contra el de ellos'), textAlign: TextAlign.center, style: GamePalette.title(24, height: 1.2, color: Colors.white)),
        ]),
      );
}

/// How a friend challenge is played, in three steps.
class FriendsHowTo extends StatelessWidget {
  const FriendsHowTo({super.key});

  static const _steps = [
    (GamePalette.podiumBlue, 'Arma tu equipo', 'Invita a miembros de tu iglesia o de toda la red.'),
    (GamePalette.wood, 'Respondan el reto diario', 'Las mismas preguntas de cada día, nada extra.'),
    (GamePalette.podiumViolet, 'Gana el mejor promedio', 'Con un bono cada día que todo el equipo responde.'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    return Column(children: [
      for (final (i, (color, title, text)) in _steps.indexed)
        GameAnimated(
          GameMove.up,
          delay: Duration(milliseconds: 120 * i),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Text('${i + 1}', textScaler: TextScaler.noScaling, style: GamePalette.title(21, color: Colors.white)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(context.tr(title), style: GamePalette.text(17, weight: FontWeight.w700, color: c.ink)),
                  Text(context.tr(text), style: GamePalette.text(14, height: 20 / 14, color: c.muted)),
                ]),
              ),
            ]),
          ),
        ),
    ]);
  }
}
