import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/word_search_map_provider.dart';
import '../../../providers/word_search_ranking_provider.dart';
import '../../../screens/word_search/word_search_routes.dart';

/// Back to playing: the member's next level, or the map. After someone passed
/// the member it is the main (green) button and invites to get the place back.
class WsRankPlayButton extends StatelessWidget {
  final WordSearchRankingProvider provider;
  final bool primary;

  const WsRankPlayButton({super.key, required this.provider, this.primary = false});

  @override
  Widget build(BuildContext context) {
    final fell = provider.motion?.fell ?? false;
    final main = primary || fell;
    final label = context.tr(fell ? 'Jugar un nivel y recuperarlo' : 'Jugar un nivel');

    void play() {
      final next = context.read<WordSearchMapProvider>().map.value?.next;
      if (next == null) {
        Navigator.of(context).maybePop();
      } else {
        openWordSearchLevel(context, next.id, replace: true);
      }
    }

    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: main
          ? FilledButton(
              onPressed: play,
              style: FilledButton.styleFrom(shape: shape),
              child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            )
          : OutlinedButton(
              onPressed: play,
              style: OutlinedButton.styleFrom(shape: shape),
              child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
            ),
    );
  }
}
