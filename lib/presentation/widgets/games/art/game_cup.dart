import 'package:material_ui/material_ui.dart';
import 'cup_art.dart';
import 'game_svg.dart';

/// The cup of the friend challenges.
class GameCup extends StatelessWidget {
  final double size;

  const GameCup({super.key, required this.size});

  @override
  Widget build(BuildContext context) => GameSvg(cupArt, viewBox: cupGrid, width: size, height: size);
}
