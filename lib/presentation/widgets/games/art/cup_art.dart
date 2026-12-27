import 'package:material_ui/material_ui.dart';
import '../../../../design_system.dart';
import 'game_svg.dart';

const Size cupGrid = Size(120, 120);

/// The cup of the friend challenges.
const List<GameShape> cupArt = [
  (d: 'M30 22 H14 C10 46 24 58 38 60 M90 22 H106 C110 46 96 58 82 60', color: GamePalette.cupShade, stroke: 8, opacity: 1),
  (d: 'M28 12 H92 V44 C92 68 78 80 60 80 C42 80 28 68 28 44 Z', color: GamePalette.gold, stroke: 0, opacity: 1),
  (d: 'M60 12 H92 V44 C92 68 78 80 60 80 Z', color: GamePalette.star, stroke: 0, opacity: 1),
  (d: 'M53 78 H67 V94 H53 Z', color: GamePalette.cupShade, stroke: 0, opacity: 1),
  (d: 'M39 92 H81 C86 92 86 92 86 97 V103 C86 108 86 108 81 108 H39 C34 108 34 108 34 103 V97 C34 92 34 92 39 92 Z', color: GamePalette.wood, stroke: 0, opacity: 1),
  (d: 'M60.0 26.0 L64.2 37.2 L76.2 37.7 L66.8 45.2 L70.0 56.8 L60.0 50.2 L50.0 56.8 L53.2 45.2 L43.8 37.7 L55.8 37.2 Z', color: Colors.white, stroke: 0, opacity: 1),
];

const Size envelopeGrid = Size(150, 104);

/// The envelope of an invitation; its seal is the cover of the challenge.
const List<GameShape> envelopeArt = [
  (d: 'M14 0 H136 C150 0 150 0 150 14 V90 C150 104 150 104 136 104 H14 C0 104 0 104 0 90 V14 C0 0 0 0 14 0 Z', color: Colors.white, stroke: 0, opacity: 1),
  (d: 'M4 8 L75 62 L146 8', color: GamePalette.paperLine, stroke: 5, opacity: 1),
];
