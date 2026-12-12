import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/word_search_ranking_provider.dart';
import '../../widgets/daily_challenge/adaptive/challenge_breakpoints.dart';
import '../../widgets/daily_challenge/challenge_message_view.dart';
import '../../widgets/word_search/ranking/ws_rank_menu.dart';
import '../../widgets/word_search/ranking/ws_ranking_compact.dart';
import '../../widgets/word_search/ranking/ws_ranking_wide.dart';
import '../../widgets/word_search/ws_stars_pill.dart';

/// Places by stars: this week or always, in the member's church or every
/// church. The place seen last time shows first and then moves, with an
/// animation, to the new one.
class WordSearchRankingScreen extends StatefulWidget {
  const WordSearchRankingScreen({super.key});

  @override
  State<WordSearchRankingScreen> createState() => _WordSearchRankingScreenState();
}

class _WordSearchRankingScreenState extends State<WordSearchRankingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<WordSearchRankingProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WordSearchRankingProvider>();
    final board = provider.board;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Posiciones')),
        actions: [
          if (board != null) WsStarsPill(stars: board.totalStars),
          if (board != null) WsRankMenu(provider: provider),
        ],
      ),
      body: board == null
          ? provider.loading
              ? const Center(child: CircularProgressIndicator())
              : ChallengeMessageView(
                  icon: Icons.emoji_events_outlined,
                  title: provider.error ?? context.tr('No pudimos cargar las posiciones.'),
                  onRetry: provider.load,
                )
          : LayoutBuilder(
              builder: (context, constraints) => ChallengeBreakpoints.isWide(constraints.maxWidth)
                  ? WsRankingWide(provider: provider)
                  : WsRankingCompact(provider: provider),
            ),
    );
  }
}
