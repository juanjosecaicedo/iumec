import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/word_search_play.dart';
import '../../providers/word_search_game_provider.dart';
import 'fx/ws_fx.dart';

/// The words to find. When a word lands on its chip, the chip takes the color
/// of its stroke on the grid, is struck through and gives a little jump.
class WsWordChips extends StatelessWidget {
  final WordSearchGameProvider game;
  final WsFx fx;

  const WsWordChips({super.key, required this.game, required this.fx});

  @override
  Widget build(BuildContext context) {
    final order = [for (final f in game.found) f.word];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final w in game.puzzle!.words)
          KeyedSubtree(
            key: fx.chipKey(w.word),
            child: _Chip(
              word: w,
              tone: fx.landed.contains(w.word) ? LuminaFaithDesignSystem.wordTone(order.indexOf(w.word)) : null,
            ),
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final WordSearchWordItem word;

  /// The word's color once found; null while it is missing.
  final Color? tone;

  const _Chip({required this.word, required this.tone});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final found = tone != null;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      key: ValueKey(found),
      tween: Tween(begin: found && !reduced ? 1.22 : 1, end: 1),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: tone ?? LuminaFaithDesignSystem.wordSky(context).card,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          word.display.toUpperCase(),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
            color: found ? Colors.white : cs.onSurface,
            decoration: found ? TextDecoration.lineThrough : null,
            decorationColor: Colors.white,
          ),
        ),
      ),
    );
  }
}
