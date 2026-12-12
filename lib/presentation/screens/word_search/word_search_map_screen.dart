import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/word_search_map_provider.dart';
import '../../widgets/daily_challenge/challenge_message_view.dart';
import '../../widgets/word_search/ws_continue_button.dart';
import '../../widgets/word_search/ws_map_body.dart';
import '../../widgets/word_search/ws_stars_pill.dart';
import 'word_search_routes.dart';

/// The Bible word search map: worlds of levels played in order, as many as
/// the member likes. Each completed word search is one more level.
class WordSearchMapScreen extends StatefulWidget {
  const WordSearchMapScreen({super.key});

  @override
  State<WordSearchMapScreen> createState() => _WordSearchMapScreenState();
}

class _WordSearchMapScreenState extends State<WordSearchMapScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<WordSearchMapProvider>().refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WordSearchMapProvider>();
    final map = provider.map.value;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Sopa bíblica')),
        actions: [
          IconButton(
            tooltip: context.tr('Posiciones'),
            icon: const Icon(Icons.emoji_events_outlined),
            onPressed: () => openWordSearchRanking(context),
          ),
          if (map != null) WsStarsPill(stars: map.stats.totalStars),
        ],
      ),
      body: map == null
          ? provider.map.loading
              ? const Center(child: CircularProgressIndicator())
              : ChallengeMessageView(
                  icon: Icons.grid_on_rounded,
                  title: provider.map.error ?? context.tr('No pudimos cargar la sopa de letras.'),
                  onRetry: provider.load,
                )
          : map.worlds.isEmpty && map.endless == null
              ? ChallengeMessageView(
                  icon: Icons.grid_on_rounded,
                  title: context.tr('Pronto habrá niveles'),
                  message: context.tr('Tu iglesia está preparando los primeros mundos.'),
                )
              : RefreshIndicator(
                  onRefresh: provider.refresh,
                  child: WsMapBody(provider: provider, onOpen: (id) => openWordSearchLevel(context, id)),
                ),
      bottomNavigationBar: map == null
          ? null
          : WsContinueButton(map: map, onPressed: () => openWordSearchLevel(context, map.next!.id)),
    );
  }
}
