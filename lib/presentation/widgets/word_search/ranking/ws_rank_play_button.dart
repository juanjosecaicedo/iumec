import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../design_system.dart';
import '../../../providers/word_search_map_provider.dart';
import '../../../providers/word_search_ranking_provider.dart';
import '../../../screens/word_search/word_search_routes.dart';
import '../../games/stage/game_button.dart';

/// Back to playing: the member's next level, or the map. After someone passed
/// the member it invites to get the place back.
class WsRankPlayButton extends StatelessWidget {
  final WordSearchRankingProvider provider;

  const WsRankPlayButton({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final fell = provider.motion?.fell ?? false;
    final label = context.tr(fell ? 'Jugar un nivel y recuperarlo' : 'Seguir jugando');

    void play() {
      final next = context.read<WordSearchMapProvider>().map.value?.next;
      if (next == null) {
        Navigator.of(context).maybePop();
      } else {
        openWordSearchLevel(context, next.id, replace: true);
      }
    }

    final c = GamePalette.of(context);
    return GameButton(label: label, color: c.ink, textColor: c.card, onPressed: play);
  }
}
