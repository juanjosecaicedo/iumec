import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import 'ws_card.dart';

/// Covers the grid while the level is paused.
class WsPausedCard extends StatelessWidget {
  final VoidCallback onResume;

  const WsPausedCard({super.key, required this.onResume});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: WsCard(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.pause_circle_outline_rounded, size: 48, color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(context.tr('En pausa'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            FilledButton(onPressed: onResume, child: Text(context.tr('Continuar'))),
          ],
        ),
      ),
    );
  }
}
