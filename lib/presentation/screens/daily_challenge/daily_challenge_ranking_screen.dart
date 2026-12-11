import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_challenge_extras_provider.dart';
import '../../widgets/daily_challenge/challenge_message_view.dart';
import '../../widgets/daily_challenge/challenge_period_selector.dart';
import '../../widgets/daily_challenge/challenge_ranking_row.dart';
import '../../widgets/daily_challenge/motion/challenge_fade_in.dart';
import '../../widgets/daily_challenge/ranking/challenge_my_rank_card.dart';
import '../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';

/// The ranking of the church, or of the whole network when the church plays in
/// it, for the week, month or all time, with the member's own place on top.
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
      context.read<DailyChallengeExtrasProvider>().loadRanking('month');
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DailyChallengeExtrasProvider>();
    final ranking = provider.ranking;
    final cs = Theme.of(context).colorScheme;
    final me = ranking?.me ?? ranking?.entries.where((e) => e.isMe).firstOrNull;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Ranking'))),
      body: ChallengeReadable(child: RefreshIndicator(
        onRefresh: () => provider.loadRanking(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (ranking != null && (ranking.isNetwork || ranking.churchName != null))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(ranking.isNetwork ? context.tr('Toda la red') : ranking.churchName!, style: TextStyle(color: cs.onSurfaceVariant)),
              ),
            ChallengePeriodSelector(value: provider.period, onChanged: provider.loadRanking),
            const SizedBox(height: 12),
            if (provider.rankingLoading && ranking == null)
              const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
            else if (provider.rankingError != null && ranking == null)
              ChallengeMessageView(
                icon: Icons.emoji_events_outlined,
                title: provider.rankingError!,
                onRetry: () => provider.loadRanking(),
              )
            else if (ranking == null || ranking.entries.isEmpty)
              ChallengeMessageView(
                icon: Icons.emoji_events_outlined,
                title: context.tr('Aún no hay puntos en este período'),
                message: context.tr('Responde el reto de hoy y aparece en el ranking.'),
              )
            else ...[
              if (me != null) ChallengeMyRankCard(me: me, entries: ranking.entries),
              ...staggered([for (final entry in ranking.entries) ChallengeRankingRow(entry: entry)]),
            ],
            const SizedBox(height: 16),
            Text(
              context.tr('Solo aparece tu nombre y la inicial del apellido. Puedes ocultarte desde Mi Perfil.'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
            ),
          ],
        ),
      )),
    );
  }
}
