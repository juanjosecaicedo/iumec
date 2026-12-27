import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import 'game_svg.dart';

/// The grid of the streak's shield.
const Size shieldGrid = Size(52, 60);

/// A shield that covers a day of the streak.
const List<GameShape> shieldArt = [
  (d: 'M26 2 L49 10 L49 28 C49 43 39 53 26 58 C13 53 3 43 3 28 L3 10 Z', color: GamePalette.mint, stroke: 0, opacity: 1),
  (d: 'M26 2 L49 10 L49 28 C49 43 39 53 26 58 Z', color: GamePalette.mintDeep, stroke: 0, opacity: 1),
  (d: 'M16 30 L23.5 37.5 L37 22', color: GamePalette.mintInk, stroke: 5, opacity: 1),
];

/// The same shield without its check, for small sizes.
const List<GameShape> plainShield = [
  (d: 'M26 2 L49 10 L49 28 C49 43 39 53 26 58 C13 53 3 43 3 28 L3 10 Z', color: GamePalette.mint, stroke: 0, opacity: 1),
];

/// The grid of the league's shield.
const Size leagueShieldGrid = Size(64, 72);

/// The white shield behind the league's emblem.
const List<GameShape> leagueShield = [
  (d: 'M32 3 L60 12 L60 36 C60 54 47 64 32 69 C17 64 4 54 4 36 L4 12 Z', color: Colors.white, stroke: 0, opacity: 1),
];

/// The wheat of the Espiga league.
const List<GameShape> leagueWheat = [
  (d: 'M32 57 L32 26', color: GamePalette.wood, stroke: 4, opacity: 1),
  (d: 'M36.5 19 C36.5 23.39 34.47 27 32 27 C29.53 27 27.5 23.39 27.5 19 C27.5 14.61 29.53 11 32 11 C34.47 11 36.5 14.61 36.5 19 Z', color: GamePalette.wheat, stroke: 0, opacity: 1),
  (d: 'M26.39 26.88 C28.57 30.37 28.84 34.2 26.97 35.36 C25.11 36.52 21.79 34.61 19.61 31.12 C17.43 27.63 17.16 23.8 19.03 22.64 C20.89 21.48 24.21 23.39 26.39 26.88 Z', color: GamePalette.wheat, stroke: 0, opacity: 1),
  (d: 'M44.39 31.12 C42.21 34.61 38.89 36.52 37.03 35.36 C35.16 34.2 35.43 30.37 37.61 26.88 C39.79 23.39 43.11 21.48 44.97 22.64 C46.84 23.8 46.57 27.63 44.39 31.12 Z', color: GamePalette.wheat, stroke: 0, opacity: 1),
  (d: 'M26.39 39.88 C28.57 43.37 28.84 47.2 26.97 48.36 C25.11 49.52 21.79 47.61 19.61 44.12 C17.43 40.63 17.16 36.8 19.03 35.64 C20.89 34.48 24.21 36.39 26.39 39.88 Z', color: GamePalette.wheat, stroke: 0, opacity: 1),
  (d: 'M44.39 44.12 C42.21 47.61 38.89 49.52 37.03 48.36 C35.16 47.2 35.43 43.37 37.61 39.88 C39.79 36.39 43.11 34.48 44.97 35.64 C46.84 36.8 46.57 40.63 44.39 44.12 Z', color: GamePalette.wheat, stroke: 0, opacity: 1),
];

/// The grid of the padlock that closes a world.
const Size padlockGrid = Size(72, 84);

/// The padlock, closed.
const List<GameShape> padlock = [
  (d: 'M20 40 L20 24 C20 15.22 27.22 8 36 8 C44.78 8 52 15.22 52 24 L52 40', color: GamePalette.steel, stroke: 9, opacity: 1),
  (d: 'M19 36 L53 36 C60.13 36 66 41.87 66 49 L66 69 C66 76.13 60.13 82 53 82 L19 82 C11.87 82 6 76.13 6 69 L6 49 C6 41.87 11.87 36 19 36 Z', color: GamePalette.star, stroke: 0, opacity: 1),
  (d: 'M42 55 C42 58.29 39.29 61 36 61 C32.71 61 30 58.29 30 55 C30 51.71 32.71 49 36 49 C39.29 49 42 51.71 42 55 Z', color: GamePalette.keyhole, stroke: 0, opacity: 1),
  (d: 'M33 56 L39 56 L41 70 L31 70 Z', color: GamePalette.keyhole, stroke: 0, opacity: 1),
];

/// Its left half when it breaks.
const List<GameShape> padlockLeft = [
  (d: 'M20 40 L20 24 C20 15.22 27.22 8 36 8', color: GamePalette.steel, stroke: 9, opacity: 1),
  (d: 'M19 36 L34 36 L29 50 L39 60 L32 82 L19 82 C11.87 82 6 76.13 6 69 L6 49 C6 41.87 11.87 36 19 36 Z', color: GamePalette.star, stroke: 0, opacity: 1),
];

/// Its right half when it breaks.
const List<GameShape> padlockRight = [
  (d: 'M36 8 C44.78 8 52 15.22 52 24 L52 40', color: GamePalette.steel, stroke: 9, opacity: 1),
  (d: 'M34 36 L53 36 C60.13 36 66 41.87 66 49 L66 69 C66 76.13 60.13 82 53 82 L32 82 L39 60 L29 50 Z', color: GamePalette.goldLight, stroke: 0, opacity: 1),
];
