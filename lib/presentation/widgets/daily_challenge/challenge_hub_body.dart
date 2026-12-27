import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_challenge_provider.dart';
import 'adaptive/challenge_breakpoints.dart';
import 'challenge_hub_questions.dart';
import 'challenge_labels.dart';
import 'challenge_message_view.dart';
import 'challenge_stats_row.dart';
import 'game/challenge_game_sections.dart';
import 'motion/challenge_fade_in.dart';

/// Today's hub: one column on phones; on tablets and computers today's
/// questions and the game side by side.
class ChallengeHubBody extends StatelessWidget {
  const ChallengeHubBody({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DailyChallengeProvider>();
    final today = provider.today;

    if (today == null) {
      return ListView(children: [
        if (provider.loading)
          const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
        else
          ChallengeMessageView(
            icon: Icons.cloud_off_outlined,
            title: context.tr('No pudimos cargar el reto'),
            message: provider.error,
            onRetry: provider.load,
          ),
      ]);
    }
    if (!today.enabled) {
      return ListView(children: [
        ChallengeMessageView(
          icon: Icons.event_busy_outlined,
          title: context.tr('El reto diario no está disponible en tu iglesia.'),
        ),
      ]);
    }

    final date = Text(ChallengeLabels.date(context, today.date), style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant));
    final stats = ChallengeStatsRow(stats: provider.stats, showRank: today.settings.rankingVisible);
    final questions = ChallengeHubQuestions(today: today);

    return LayoutBuilder(builder: (context, constraints) {
      // Tablets and computers: today's questions on the left, the game beside them.
      if (ChallengeBreakpoints.isWide(constraints.maxWidth)) {
        return ListView(padding: const EdgeInsets.fromLTRB(28, 12, 28, 32), children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(flex: 6, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: staggered([date, const SizedBox(height: 12), questions, stats]))),
            const SizedBox(width: 24),
            Expanded(flex: 5, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: staggered([const ChallengeGameSections()]))),
          ]),
        ]);
      }
      // Phones: today's questions first, ready to play; then the game (streak,
      // missions, league, cell, badges) and the points.
      return ChallengeReadable(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: staggered([date, const SizedBox(height: 12), questions, const SizedBox(height: 4), const ChallengeGameSections(), stats]),
        ),
      );
    });
  }
}
