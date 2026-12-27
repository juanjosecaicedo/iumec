import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/word_search_ranking.dart';
import '../../../../design_system.dart';
import '../../../providers/word_search_ranking_provider.dart';
import '../../games/stage/game_stage_bar.dart';
import '../../ranking/rank_pill.dart';
import '../../ranking/rank_row.dart';
import '../../ranking/rank_skin.dart';
import '../../ranking/rank_tabs.dart';
import '../../ranking/rank_view.dart';
import 'ws_rank_format.dart';
import 'ws_rank_menu.dart';
import 'ws_rank_note.dart';
import 'ws_rank_play_button.dart';
import 'ws_rank_scope.dart';

/// The word search ranking under the sky of the game.
class WsRankingView extends StatelessWidget {
  final WordSearchRankingProvider provider;
  final WordSearchLeaderboard board;

  const WsRankingView({super.key, required this.provider, required this.board});

  static const _periods = [WordSearchRankPeriod.week, WordSearchRankPeriod.all];

  @override
  Widget build(BuildContext context) {
    const skin = RankSkin.words;
    final everyone = board.scope == WordSearchRankScope.all;
    return RankView(
      skin: skin,
      stageId: (board.period, board.scope),
      moveId: provider.motionId,
      move: wsRankMove(provider.motion),
      podium: [for (final e in board.podium) wsRankEntry(e, showChurch: everyone)],
      rows: [for (final e in board.around) wsRankEntry(e, showChurch: everyone)],
      parts: (
        bar: GameStageBar(title: 'Posiciones', color: skin.ink(context), buttonColor: skin.chrome(context), actions: [
          RankPill(
            skin: skin,
            icon: const Icon(Icons.star_rounded, size: 18, color: GamePalette.star),
            value: rankFigure(board.totalStars),
            label: context.tr('{n} estrellas').replaceAll('{n}', '${board.totalStars}'),
          ),
          WsRankMenu(provider: provider),
        ]),
        tabs: RankTabs(
          skin: skin,
          labels: const ['Esta semana', 'Siempre'],
          selected: _periods.indexOf(provider.period),
          onSelect: (i) => provider.setPeriod(_periods[i]),
        ),
        scope: WsRankScope(provider: provider),
        note: board.hidden || board.me.rank == null ? WsRankNote(provider: provider, board: board) : null,
        button: WsRankPlayButton(provider: provider),
        words: (won: 'Ganaste {n} estrellas', passedBy: '{name} te pasó por {n} ★'),
      ),
    );
  }
}
