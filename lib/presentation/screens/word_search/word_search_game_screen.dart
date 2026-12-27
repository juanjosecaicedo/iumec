import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/word_search_game_provider.dart';
import '../../widgets/daily_challenge/challenge_message_view.dart';
import '../../widgets/games/game_sound_button.dart';
import '../../widgets/word_search/fx/ws_fx.dart';
import '../../widgets/word_search/ws_exit_dialog.dart';
import '../../widgets/word_search/ws_game_body.dart';
import '../../widgets/word_search/ws_game_header.dart';
import '../../widgets/word_search/ws_sky_scene.dart';
import 'word_search_play_session.dart';

/// Plays one level. When it is finished, and the grid has celebrated, the
/// result replaces this screen.
class WordSearchGameScreen extends StatefulWidget {
  final int levelId;

  const WordSearchGameScreen({super.key, required this.levelId});

  @override
  State<WordSearchGameScreen> createState() => _WordSearchGameScreenState();
}

class _WordSearchGameScreenState extends State<WordSearchGameScreen> with WordSearchPlaySession {
  @override
  late final WordSearchGameProvider game = sl<WordSearchGameProvider>()..start(widget.levelId);
  @override
  final WsFx fx = WsFx();

  Future<void> _leave() async {
    final puzzle = game.puzzle;
    if (puzzle == null || !await confirmWsExit(context, found: game.found.length, total: puzzle.words.length)) return;
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([game, fx]),
      builder: (context, _) {
        final puzzle = game.puzzle;
        final sky = LuminaFaithDesignSystem.wordSky(context).sky;
        return PopScope<Object?>(
          canPop: game.found.isEmpty || game.result != null,
          onPopInvokedWithResult: (didPop, _) => didPop ? null : _leave(),
          child: Scaffold(
            backgroundColor: sky,
            appBar: AppBar(
              backgroundColor: sky,
              titleSpacing: 0,
              title: puzzle == null ? Text(context.tr('Sopa bíblica')) : WsGameTitle(puzzle: puzzle),
              actions: [
                if (puzzle != null)
                  WsClockPill(elapsed: () => game.elapsed, running: game.result == null && !game.allFound && !game.paused),
                const GameSoundButton(),
              ],
            ),
            body: WsSkyScene(
              child: SafeArea(
                child: game.loading
                    ? const Center(child: CircularProgressIndicator())
                    : puzzle == null
                        ? ChallengeMessageView(
                            icon: Icons.lock_outline_rounded,
                            title: game.error ?? context.tr('No pudimos abrir el nivel.'),
                            onRetry: () => game.start(widget.levelId),
                          )
                        : WsGameBody(game: game, fx: fx),
              ),
            ),
          ),
        );
      },
    );
  }
}
