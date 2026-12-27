import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/word_search_map_provider.dart';
import '../../widgets/daily_challenge/challenge_message_view.dart';
import '../../widgets/word_search/map/ws_map_bar.dart';
import '../../widgets/word_search/map/ws_map_body.dart';
import '../../widgets/word_search/ws_sky_scene.dart';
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
    final empty = map != null && map.worlds.isEmpty && map.endless == null;
    return Scaffold(
      backgroundColor: LuminaFaithDesignSystem.wordSky(context).sky,
      body: WsSkyScene(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: map == null || empty
                  ? Column(children: [
                      Padding(padding: const EdgeInsets.fromLTRB(10, 12, 10, 0), child: WsMapBar(stars: map?.stats.totalStars ?? 0)),
                      Expanded(child: Center(child: _message(context, provider, empty))),
                    ])
                  : WsMapBody(provider: provider, onOpen: (id) => openWordSearchLevel(context, id)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _message(BuildContext context, WordSearchMapProvider provider, bool empty) {
    if (empty) {
      return ChallengeMessageView(
        icon: Icons.grid_on_rounded,
        title: context.tr('Pronto habrá niveles'),
        message: context.tr('Tu iglesia está preparando los primeros mundos.'),
      );
    }
    if (provider.map.loading) return const CircularProgressIndicator();
    return ChallengeMessageView(
      icon: Icons.grid_on_rounded,
      title: provider.map.error ?? context.tr('No pudimos cargar la sopa de letras.'),
      onRetry: provider.load,
    );
  }
}
