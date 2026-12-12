import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/word_search_game_provider.dart';
import '../../providers/word_search_map_provider.dart';
import '../../widgets/daily_challenge/challenge_message_view.dart';
import '../../widgets/word_search/ws_game_body.dart';
import '../../widgets/word_search/ws_game_header.dart';
import 'word_search_result_screen.dart';
import '../../../core/services/screen_awake.dart';

/// Plays one level. When it is finished, the result replaces this screen.
class WordSearchGameScreen extends StatefulWidget {
  final int levelId;

  const WordSearchGameScreen({super.key, required this.levelId});

  @override
  State<WordSearchGameScreen> createState() => _WordSearchGameScreenState();
}

class _WordSearchGameScreenState extends State<WordSearchGameScreen> {
  late final WordSearchGameProvider _game = sl<WordSearchGameProvider>()..start(widget.levelId);
  // The screen stays on while the level is being played (not paused or finished).
  final _playing = ValueNotifier(false);
  late final ScreenAwake _awake;
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    _awake = ScreenAwake([_playing]);
    _game.addListener(_onChange);
  }

  void _onChange() {
    _playing.value = _game.puzzle != null && _game.result == null && !_game.paused;
    final result = _game.result;
    if (result == null || _shown || !mounted) return;
    _shown = true;
    final map = context.read<WordSearchMapProvider>()..refresh();
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
      builder: (_) => ChangeNotifierProvider<WordSearchMapProvider>.value(
        value: map,
        child: WordSearchResultScreen(puzzle: _game.puzzle!, result: result),
      ),
    ));
  }

  @override
  void dispose() {
    _game.removeListener(_onChange);
    _awake.dispose();
    _playing.dispose();
    _game.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<WordSearchGameProvider>.value(
      value: _game,
      child: Consumer<WordSearchGameProvider>(builder: (context, game, _) {
        final puzzle = game.puzzle;
        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: puzzle == null ? Text(context.tr('Sopa bíblica')) : WsGameTitle(puzzle: puzzle),
            actions: [
              if (puzzle != null)
                WsClockPill(elapsed: () => game.elapsed, running: game.result == null && !game.allFound && !game.paused),
            ],
          ),
          body: SafeArea(
            child: game.loading
                ? const Center(child: CircularProgressIndicator())
                : puzzle == null
                    ? ChallengeMessageView(
                        icon: Icons.lock_outline_rounded,
                        title: game.error ?? context.tr('No pudimos abrir el nivel.'),
                        onRetry: () => game.start(widget.levelId),
                      )
                    : WsGameBody(game: game),
          ),
        );
      }),
    );
  }
}
