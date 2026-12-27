import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import 'game_svg.dart';

/// The grid of the big chest.
const Size chestGrid = Size(220, 190);

/// Its shadow and the dark inside.
const List<GameShape> chestBack = [
  (d: 'M202 176 C202 181.49 160.47 186 110 186 C59.53 186 18 181.49 18 176 C18 170.51 59.53 166 110 166 C160.47 166 202 170.51 202 176 Z', color: GamePalette.tealTrack, stroke: 0, opacity: 1),
  (d: 'M34 84 L186 84 C188.19 84 190 85.81 190 88 L190 110 C190 112.19 188.19 114 186 114 L34 114 C31.81 114 30 112.19 30 110 L30 88 C30 85.81 31.81 84 34 84 Z', color: GamePalette.woodDark, stroke: 0, opacity: 1),
];

/// The light that comes out when it opens.
const List<GameShape> chestRays = [
  (d: 'M110 96 L-6 6 L18 -18 Z M110 96 L88 -34 L132 -34 Z M110 96 L202 -18 L226 6 Z', color: GamePalette.goldPale, stroke: 0, opacity: 0.75),
];

/// The coins, seen only when it is open.
const List<GameShape> chestCoins = [
  (d: 'M83 96 C83 103.13 77.13 109 70 109 C62.87 109 57 103.13 57 96 C57 88.87 62.87 83 70 83 C77.13 83 83 88.87 83 96 Z', color: GamePalette.gold, stroke: 0, opacity: 1),
  (d: 'M113 90 C113 98.23 106.23 105 98 105 C89.77 105 83 98.23 83 90 C83 81.77 89.77 75 98 75 C106.23 75 113 81.77 113 90 Z', color: GamePalette.goldLight, stroke: 0, opacity: 1),
  (d: 'M142 92 C142 99.68 135.68 106 128 106 C120.32 106 114 99.68 114 92 C114 84.32 120.32 78 128 78 C135.68 78 142 84.32 142 92 Z', color: GamePalette.gold, stroke: 0, opacity: 1),
  (d: 'M166 97 C166 103.58 160.58 109 154 109 C147.42 109 142 103.58 142 97 C142 90.42 147.42 85 154 85 C160.58 85 166 90.42 166 97 Z', color: GamePalette.goldLight, stroke: 0, opacity: 1),
];

/// The front, with its straps.
const List<GameShape> chestBox = [
  (d: 'M34 100 L186 100 C191.49 100 196 104.51 196 110 L196 164 C196 169.49 191.49 174 186 174 L34 174 C28.51 174 24 169.49 24 164 L24 110 C24 104.51 28.51 100 34 100 Z', color: GamePalette.wood, stroke: 0, opacity: 1),
  (d: 'M26 136 L194 136', color: GamePalette.woodDeep, stroke: 4, opacity: 1),
  (d: 'M24 100 L196 100 L196 112 L24 112 Z', color: GamePalette.gold, stroke: 0, opacity: 1),
  (d: 'M44 100 L60 100 L60 174 L44 174 Z', color: GamePalette.gold, stroke: 0, opacity: 1),
  (d: 'M160 100 L176 100 L176 174 L160 174 Z', color: GamePalette.gold, stroke: 0, opacity: 1),
];

/// The lid and its lock; it rises 34 and flattens when it opens.
const List<GameShape> chestLid = [
  (d: 'M24 104 L24 78 C24 52.67 36.67 40 62 40 L158 40 C183.33 40 196 52.67 196 78 L196 104 Z', color: GamePalette.woodLight, stroke: 0, opacity: 1),
  (d: 'M44 104 L44 48 C48 44 53.33 41.67 60 41 L60 104 Z M160 104 L160 41 C166.67 41.67 172 44 176 48 L176 104 Z', color: GamePalette.gold, stroke: 0, opacity: 1),
  (d: 'M24 94 L196 94 L196 104 L24 104 Z', color: GamePalette.gold, stroke: 0, opacity: 1),
  (d: 'M102 84 L118 84 C122.39 84 126 87.61 126 92 L126 114 C126 118.39 122.39 122 118 122 L102 122 C97.61 122 94 118.39 94 114 L94 92 C94 87.61 97.61 84 102 84 Z', color: GamePalette.goldPale, stroke: 0, opacity: 1),
  (d: 'M115 99 C115 101.74 112.74 104 110 104 C107.26 104 105 101.74 105 99 C105 96.26 107.26 94 110 94 C112.74 94 115 96.26 115 99 Z', color: GamePalette.lockInk, stroke: 0, opacity: 1),
  (d: 'M107 100 L113 100 L115 113 L105 113 Z', color: GamePalette.lockInk, stroke: 0, opacity: 1),
];

/// The grid of the small chest.
const Size smallChestGrid = Size(64, 56);

/// The small chest of the hub.
const List<GameShape> smallChest = [
  (d: 'M4 26 L4 18 C4 8.67 8.67 4 18 4 L46 4 C55.33 4 60 8.67 60 18 L60 26 Z', color: GamePalette.woodLight, stroke: 0, opacity: 1),
  (d: 'M9 26 L55 26 C57.74 26 60 28.26 60 31 L60 49 C60 51.74 57.74 54 55 54 L9 54 C6.26 54 4 51.74 4 49 L4 31 C4 28.26 6.26 26 9 26 Z', color: GamePalette.wood, stroke: 0, opacity: 1),
  (d: 'M4 23 L60 23 L60 30 L4 30 Z', color: GamePalette.gold, stroke: 0, opacity: 1),
  (d: 'M12 5.5 L12 54 L18 54 L18 4 Z M46 4 L46 54 L52 54 L52 5.5 Z', color: GamePalette.gold, stroke: 0, opacity: 1),
  (d: 'M30 20 L34 20 C36.19 20 38 21.81 38 24 L38 31 C38 33.19 36.19 35 34 35 L30 35 C27.81 35 26 33.19 26 31 L26 24 C26 21.81 27.81 20 30 20 Z', color: GamePalette.goldPale, stroke: 0, opacity: 1),
];
