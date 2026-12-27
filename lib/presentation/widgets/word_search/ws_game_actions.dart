import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';

/// The bottom of the level: the hint button, named by what the next hint
/// shows and what it costs, and the pause button. Solid, over the hills.
class WsGameActions extends StatelessWidget {
  final bool busy;
  final bool paused;

  /// Hints already taken for the next word (0 to 3).
  final int step;
  final List<int> costs;
  final VoidCallback onHint;
  final VoidCallback onPause;

  const WsGameActions({
    super.key,
    required this.busy,
    required this.paused,
    required this.step,
    required this.costs,
    required this.onHint,
    required this.onPause,
  });

  static const _labels = ['Pista · zona', 'Pista · primera letra', 'Pista · palabra'];

  @override
  Widget build(BuildContext context) {
    final canHint = step < _labels.length;
    final cost = step < costs.length ? ' · −${costs[step]}' : '';
    final solid = OutlinedButton.styleFrom(
      backgroundColor: LuminaFaithDesignSystem.wordSky(context).card,
      disabledBackgroundColor: LuminaFaithDesignSystem.wordSky(context).card,
      side: BorderSide.none,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: busy || paused || !canHint ? null : onHint,
              icon: const Icon(Icons.lightbulb_outline_rounded),
              label: Text(canHint ? '${context.tr(_labels[step])}$cost' : context.tr('Sin más pistas para esta palabra')),
              style: solid.copyWith(minimumSize: const WidgetStatePropertyAll(Size.fromHeight(54))),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 52,
            height: 52,
            child: OutlinedButton(
              onPressed: onPause,
              style: solid.copyWith(padding: const WidgetStatePropertyAll(EdgeInsets.zero)),
              child: Icon(paused ? Icons.play_arrow_rounded : Icons.pause_rounded, semanticLabel: context.tr(paused ? 'Continuar' : 'Pausa')),
            ),
          ),
        ],
      ),
    );
  }
}
