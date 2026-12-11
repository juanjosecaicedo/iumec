import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../providers/word_search_map_provider.dart';
import 'word_search_game_screen.dart';
import 'word_search_map_screen.dart';

/// Gives a word search screen the map provider (shared, so results refresh it).
Widget withWordSearchMap(Widget child) => ChangeNotifierProvider<WordSearchMapProvider>.value(
      value: sl<WordSearchMapProvider>(),
      child: child,
    );

Future<void> openWordSearchMap(BuildContext context) => Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => withWordSearchMap(const WordSearchMapScreen())),
    );

Future<void> openWordSearchLevel(BuildContext context, int levelId, {bool replace = false}) {
  final route = MaterialPageRoute<void>(builder: (_) => withWordSearchMap(WordSearchGameScreen(levelId: levelId)));
  final navigator = Navigator.of(context);
  return replace ? navigator.pushReplacement(route) : navigator.push(route);
}
