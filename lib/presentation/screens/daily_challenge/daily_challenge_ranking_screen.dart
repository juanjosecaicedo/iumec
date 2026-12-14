import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_challenge_extras_provider.dart';
import '../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../../widgets/daily_challenge/challenge_message_view.dart';
import '../../widgets/daily_challenge/ranking/challenge_rank_menu.dart';
import '../../widgets/daily_challenge/ranking/challenge_rank_streak_pill.dart';
import '../../widgets/daily_challenge/ranking/challenge_ranking_compact.dart';
import '../../widgets/daily_challenge/ranking/challenge_ranking_wide.dart';

/// The ranking of the church, or of the whole network when the church plays in
/// it, for the week, month or all time: the podium and the members around the
/// member. When their place changed since they last looked (on any device),
/// the rows slide from the old order to the new one.
class DailyChallengeRankingScreen extends StatefulWidget {
  const DailyChallengeRankingScreen({super.key});

  @override
  State<DailyChallengeRankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<DailyChallengeRankingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<DailyChallengeExtrasProvider>().loadRanking();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DailyChallengeExtrasProvider>();
    final ranking = provider.ranking;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Ranking')),
        actions: [
          const ChallengeRankStreakPill(),
          if (ranking != null) ChallengeRankMenu(provider: provider),
        ],
      ),
      body: ranking == null
          ? provider.rankingLoading
              ? const Center(child: CircularProgressIndicator())
              : ChallengeMessageView(
                  icon: Icons.emoji_events_outlined,
                  title: provider.rankingError ?? context.tr('No pudimos cargar el ranking.'),
                  onRetry: () => provider.loadRanking(),
                )
          : LayoutBuilder(
              builder: (context, constraints) => ChallengeBreakpoints.isWide(constraints.maxWidth)
                  ? ChallengeRankingWide(provider: provider)
                  : ChallengeRankingCompact(provider: provider),
            ),
    );
  }
}
