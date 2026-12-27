import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/services/screen_awake.dart';
import '../../providers/word_search_game_provider.dart';
import '../../providers/word_search_map_provider.dart';
import '../../widgets/games/game_feel.dart';
import '../../widgets/word_search/fx/ws_fx.dart';
import 'word_search_game_screen.dart';
import 'word_search_result_screen.dart';

/// What goes on around a level while it is played: the screen stays on, the
/// clock stops when the member leaves the app, and the result
/// opens once both the server and the celebration are done.
mixin WordSearchPlaySession on State<WordSearchGameScreen> {
  WordSearchGameProvider get game;
  WsFx get fx;

  final _playing = ValueNotifier(false);
  late final ScreenAwake _awake;
  late final AppLifecycleListener _lifecycle;
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    _awake = ScreenAwake([_playing]);
    _lifecycle = AppLifecycleListener(onHide: _onHide);
    game.addListener(_onChange);
    fx.addListener(_showResult);
    GameFeel.sound?.enterGame();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    fx.calm = MediaQuery.disableAnimationsOf(context);
  }

  /// Time away from the app does not count.
  void _onHide() {
    if (_playing.value && !game.allFound) game.togglePause();
  }

  void _onChange() {
    _playing.value = game.puzzle != null && game.result == null && !game.paused;
    fx.sync(game);
    _showResult();
  }

  void _showResult() {
    final result = game.result;
    if (result == null || !fx.finished || _shown || !mounted) return;
    _shown = true;
    final map = context.read<WordSearchMapProvider>()..refresh();
    Navigator.of(context).pushReplacement(PageRouteBuilder<void>(
      pageBuilder: (_, _, _) => ChangeNotifierProvider<WordSearchMapProvider>.value(
        value: map,
        child: WordSearchResultScreen(puzzle: game.puzzle!, result: result),
      ),
      transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
    ));
  }

  @override
  void dispose() {
    game.removeListener(_onChange);
    fx.dispose();
    _lifecycle.dispose();
    _awake.dispose();
    _playing.dispose();
    GameFeel.sound?.leaveGame();
    game.dispose();
    super.dispose();
  }
}
