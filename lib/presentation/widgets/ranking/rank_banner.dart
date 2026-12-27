import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../games/motion/game_animated.dart';
import '../games/motion/game_move.dart';
import '../word_search/ws_star_text.dart';
import 'rank_models.dart';
import 'rank_show.dart';

/// What each game says about what was won, and by how much someone passed.
typedef RankWords = ({String won, String passedBy});

/// First what the member won; when the rows stop, what changed: green if they
/// went up, calm and grey if someone passed them.
class RankBanner extends StatelessWidget {
  final RankShow show;
  final RankWords words;

  const RankBanner({super.key, required this.show, required this.words});

  @override
  Widget build(BuildContext context) {
    final c = GamePalette.of(context);
    return AnimatedBuilder(
      animation: show.clock,
      builder: (context, _) {
        final move = show.move;
        if (move == null) return const SizedBox.shrink();
        final moved = show.done && move.places > 0;
        final up = moved && move.rose;
        final text = moved ? _change(context, move) : move.gained > 0 ? context.tr(words.won).replaceAll('{n}', '${move.gained}') : '';
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(color: up ? c.rightSoft : c.soft, borderRadius: BorderRadius.circular(14)),
          child: Semantics(
            liveRegion: show.done,
            child: GameAnimated(
              GameMove.pop,
              playId: up,
              play: up,
              child: WsStarText(text, style: GamePalette.text(14, weight: FontWeight.w700, color: up ? c.accent : c.muted)),
            ),
          ),
        );
      },
    );
  }

  String _change(BuildContext context, RankMove m) {
    String places(String one, String many) => context.tr(m.places == 1 ? one : many).replaceAll('{n}', '${m.places}');
    final other = m.other;
    if (m.rose) {
      final up = places('Subiste 1 puesto', 'Subiste {n} puestos');
      return other == null ? '$up.' : context.tr('{up} y pasaste a {name}').replaceAll('{up}', up).replaceAll('{name}', _dot(other));
    }
    if (other == null || m.places > 1) return places('Bajaste 1 puesto', 'Bajaste {n} puestos');
    if (m.behind <= 0) return context.tr('{name} te pasó').replaceAll('{name}', other);
    return context.tr(words.passedBy).replaceAll('{name}', other).replaceAll('{n}', '${m.behind}');
  }

  /// "Ana R." already ends in a dot.
  static String _dot(String name) => name.endsWith('.') ? name : '$name.';
}
