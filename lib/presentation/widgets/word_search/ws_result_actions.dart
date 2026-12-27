import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import 'ws_star_text.dart';

/// The way on after a level, fixed at the bottom: next level, replay or map.
class WsResultActions extends StatelessWidget {
  final String? nextLabel;
  final VoidCallback? onNext;
  final VoidCallback onReplay;
  final VoidCallback onMap;

  const WsResultActions({super.key, required this.nextLabel, required this.onNext, required this.onReplay, required this.onMap});

  @override
  Widget build(BuildContext context) {
    final label = nextLabel;
    // Solid, so they read over the sky.
    final outlined = OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(48),
      backgroundColor: LuminaFaithDesignSystem.wordSky(context).card,
    );
    return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null) ...[
            FilledButton(
              onPressed: onNext,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
              child: WsStarText(label),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onReplay,
                  style: outlined,
                  child: Text(context.tr('Repetir')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: onMap,
                  style: outlined,
                  child: Text(context.tr('Mapa')),
                ),
              ),
            ],
          ),
        ],
    );
  }
}
