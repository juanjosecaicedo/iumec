import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';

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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null) ...[
            FilledButton(
              onPressed: onNext,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
              child: Text(label),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onReplay,
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  child: Text(context.tr('Repetir')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: onMap,
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  child: Text(context.tr('Mapa')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
