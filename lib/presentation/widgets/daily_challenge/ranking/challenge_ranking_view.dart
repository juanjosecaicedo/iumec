import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/daily_challenge_extras_provider.dart';
import '../../../providers/daily_challenge_provider.dart';
import '../../games/stage/game_panel_title.dart';
import '../../games/stage/game_stage_bar.dart';
import '../../ranking/rank_pill.dart';
import '../../ranking/rank_skin.dart';
import '../../ranking/rank_tabs.dart';
import '../../ranking/rank_view.dart';
import '../play/challenge_flame.dart';
import 'challenge_rank_format.dart';
import 'challenge_rank_menu.dart';
import 'challenge_rank_note.dart';
import 'challenge_rank_play_button.dart';

/// The ranking of the daily challenge on its violet stage.
class ChallengeRankingView extends StatelessWidget {
  final DailyChallengeExtrasProvider provider;

  const ChallengeRankingView({super.key, required this.provider});

  static const _periods = ['week', 'month', 'all'];

  @override
  Widget build(BuildContext context) {
    const skin = RankSkin.challenge;
    final ranking = provider.ranking!;
    final streak = context.watch<DailyChallengeProvider>().stats.currentStreak;
    final who = ranking.isNetwork ? context.tr('Toda la red') : (ranking.churchName ?? context.tr('Mi iglesia'));

    return RankView(
      skin: skin,
      stageId: ranking.period,
      moveId: provider.rankMotionId,
      move: challengeRankMove(provider.rankMotion),
      podium: [for (final e in ranking.podium) challengeRankEntry(context, e)],
      rows: [for (final e in ranking.around) challengeRankEntry(context, e)],
      parts: (
        bar: GameStageBar(title: 'Ranking', actions: [
          RankPill(
            skin: skin,
            icon: ChallengeFlame(size: 19, lit: streak > 0),
            value: '$streak',
            label: context.tr('Racha {n} días').replaceAll('{n}', '$streak'),
          ),
          ChallengeRankMenu(provider: provider),
        ]),
        tabs: RankTabs(
          skin: skin,
          labels: const ['Semana', 'Mes', 'Siempre'],
          selected: _periods.indexOf(provider.period),
          onSelect: (i) => provider.loadRanking(_periods[i]),
        ),
        scope: GamePanelTitle('${context.tr('Cerca de ti')} · $who', note: challengeRankResets(context, ranking.period), small: true),
        note: ranking.hidden || ranking.mine == null ? ChallengeRankNote(provider: provider) : null,
        button: ChallengeRankPlayButton(provider: provider),
        words: (won: 'Ganaste {n} puntos', passedBy: '{name} te pasó por {n} pts'),
      ),
    );
  }
}
