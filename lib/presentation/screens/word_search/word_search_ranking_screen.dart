import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/word_search_ranking.dart';
import '../../providers/word_search_ranking_provider.dart';
import '../../widgets/daily_challenge/challenge_message_view.dart';
import '../../widgets/word_search/ranking/ws_ranking_view.dart';

/// Places by stars: this week or always, in the member's church or every
/// church. The place seen last time shows first and then moves, with an
/// animation, to the new one.
class WordSearchRankingScreen extends StatefulWidget {
  const WordSearchRankingScreen({super.key});

  @override
  State<WordSearchRankingScreen> createState() => _WordSearchRankingScreenState();
}

class _WordSearchRankingScreenState extends State<WordSearchRankingScreen> {
  /// Stays on screen while another period with nothing saved loads.
  WordSearchLeaderboard? _shown;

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
    final board = _shown = provider.board ?? (provider.loading ? _shown : null);
    if (board != null) return Scaffold(body: WsRankingView(provider: provider, board: board));
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Posiciones'))),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : ChallengeMessageView(
              icon: Icons.emoji_events_outlined,
              title: provider.error ?? context.tr('No pudimos cargar las posiciones.'),
              onRetry: provider.load,
            ),
    );
  }
}
