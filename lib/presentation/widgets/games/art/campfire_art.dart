import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import 'game_svg.dart';

/// The width of the campfire's drawing; it is 390 × 390.
const Size campfireGrid = Size(390, 390);

/// The ground and the logs under the streak's flame.
const List<GameShape> campfire = [
  (d: 'M0 352 C126.67 328 256.67 328 390 352 L390 390 L0 390 Z', color: GamePalette.nightGround, stroke: 0, opacity: 1),
  (d: 'M150 338 L238 318 M150 318 L238 338', color: GamePalette.log, stroke: 13, opacity: 1),
];
