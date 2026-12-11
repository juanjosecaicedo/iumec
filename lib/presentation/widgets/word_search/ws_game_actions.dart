import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

/// The bottom of the level: the hint button, named by what the next hint
/// shows and what it costs, and the pause button.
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
    final cs = Theme.of(context).colorScheme;
    final canHint = step < _labels.length;
    final cost = step < costs.length ? ' · −${costs[step]}' : '';
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: cs.outlineVariant))),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: busy || paused || !canHint ? null : onHint,
              icon: const Icon(Icons.lightbulb_outline_rounded),
              label: Text(canHint ? '${context.tr(_labels[step])}$cost' : context.tr('Sin más pistas para esta palabra')),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 52,
            height: 52,
            child: OutlinedButton(
              onPressed: onPause,
              style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
              child: Icon(paused ? Icons.play_arrow_rounded : Icons.pause_rounded, semanticLabel: context.tr(paused ? 'Continuar' : 'Pausa')),
            ),
          ),
        ],
      ),
    );
  }
}
