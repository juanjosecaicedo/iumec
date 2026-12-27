import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import '../../games/art/game_flag.dart';
import '../../games/art/game_svg.dart';

/// The pictures of the options of a new challenge.
abstract final class FriendChoiceArt {
  static Widget teams(Color ink) => const Row(mainAxisSize: MainAxisSize.min, children: [
        GameFlag(color: GamePalette.gold, size: 34),
        GameFlag(color: GamePalette.mint, size: 34, flip: true),
      ]);

  /// Four people on their own.
  static Widget everyone(Color ink) => SizedBox(
        width: 98,
        height: 32,
        child: Stack(children: [
          for (final (i, color) in const [LuminaFaithDesignSystem.flameOuter, GamePalette.podiumBlue, GamePalette.cell, GamePalette.podiumViolet].indexed)
            Positioned(
              left: 21.0 * i,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
              ),
            ),
        ]),
      );

  static Widget church(Color ink) => _lines(ink, const [
        'M12 2 V7',
        'M10 4 H14',
        'M5 21 V12 L12 7 L19 12 V21 Z',
        'M10 21 V16 H14 V21',
      ]);

  static Widget network(Color ink) => _lines(ink, const [
        'M12 2.5 C13.4 2.5 14.5 3.6 14.5 5 C14.5 6.4 13.4 7.5 12 7.5 C10.6 7.5 9.5 6.4 9.5 5 C9.5 3.6 10.6 2.5 12 2.5 Z',
        'M5 15.5 C6.4 15.5 7.5 16.6 7.5 18 C7.5 19.4 6.4 20.5 5 20.5 C3.6 20.5 2.5 19.4 2.5 18 C2.5 16.6 3.6 15.5 5 15.5 Z',
        'M19 15.5 C20.4 15.5 21.5 16.6 21.5 18 C21.5 19.4 20.4 20.5 19 20.5 C17.6 20.5 16.5 19.4 16.5 18 C16.5 16.6 17.6 15.5 19 15.5 Z',
        'M10.8 7.3 L6.3 15.7',
        'M13.2 7.3 L17.7 15.7',
        'M7.5 18 H16.5',
      ]);

  static Widget _lines(Color ink, List<String> paths) => GameSvg(
        [for (final d in paths) (d: d, color: ink, stroke: 2, opacity: 1)],
        viewBox: const Size(24, 24),
        width: 34,
        height: 34,
      );
}
