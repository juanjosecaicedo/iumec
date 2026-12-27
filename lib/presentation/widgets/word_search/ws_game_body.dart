import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../providers/word_search_game_provider.dart';
import '../daily_challenge/adaptive/challenge_breakpoints.dart';
import 'fx/ws_flight_layer.dart';
import 'fx/ws_fx.dart';
import 'ws_game_actions.dart';
import 'ws_game_board.dart';
import 'ws_game_details.dart';

/// The level being played, on any screen. The grid never sits inside a scroll
/// view (it would take vertical and diagonal drags):
/// - phone: grid on top, words below, hint and pause at the bottom;
/// - tablet portrait: the same, centred and at most 640 wide;
/// - tablet landscape and computer: grid on the left, words and buttons on the right.
class WsGameBody extends StatelessWidget {
  final WordSearchGameProvider game;
  final WsFx fx;

  const WsGameBody({super.key, required this.game, required this.fx});

  static const double _narrowMax = 640;
  static const double _wideMax = 1200;

  @override
  Widget build(BuildContext context) {
    final actions = game.needsHiddenMessage && fx.finished
        ? null
        : WsGameActions(
            busy: game.busy || game.allFound,
            paused: game.paused,
            step: game.nextHintStep,
            costs: game.puzzle!.hintCosts,
            onHint: game.requestHint,
            onPause: game.togglePause,
          );

    return WsFlightLayer(fx: fx, child: LayoutBuilder(builder: (context, box) {
      if (ChallengeBreakpoints.isWide(box.maxWidth)) {
        final width = math.min(box.maxWidth, _wideMax) - 56;
        final side = math.min(width * 0.58, box.maxHeight - 72);
        return Center(
          child: SizedBox(
            width: width,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: SizedBox(width: side, child: WsGameBoard(game: game, fx: fx, maxSide: side)),
              ),
              const SizedBox(width: 28),
              Expanded(
                child: Column(children: [
                  const SizedBox(height: 40),
                  Expanded(child: WsGameDetails(game: game, fx: fx, padding: const EdgeInsets.only(bottom: 16))),
                  ?actions,
                ]),
              ),
            ]),
          ),
        );
      }

      final width = math.min(box.maxWidth, _narrowMax);
      final side = math.min(width - 32, box.maxHeight * 0.56);
      return Center(
        child: SizedBox(
          width: width,
          child: Column(children: [
            Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 0), child: WsGameBoard(game: game, fx: fx, maxSide: side)),
            Expanded(child: WsGameDetails(game: game, fx: fx, padding: const EdgeInsets.fromLTRB(16, 14, 16, 16))),
            ?actions,
          ]),
        ),
      );
    }));
  }
}
