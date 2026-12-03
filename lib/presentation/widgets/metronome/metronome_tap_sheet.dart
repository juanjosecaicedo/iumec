import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../design_system.dart';
import '../../providers/metronome_provider.dart';

Future<void> showMetronomeTapSheet(BuildContext context, MetronomeProvider p) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => ChangeNotifierProvider.value(value: p, child: const MetronomeTapSheet()),
    );

/// Tap tempo: tap the area to the beat and the BPM follows.
class MetronomeTapSheet extends StatelessWidget {
  const MetronomeTapSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MetronomeProvider>();
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${p.settings.bpm} BPM',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              context.tr('Toca repetidamente para ajustar el BPM'),
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Material(
              color: cs.primaryContainer,
              borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
              child: InkWell(
                borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
                // Down, not up: the tap counts the moment the finger lands.
                onTapDown: (_) => p.tap(),
                onTap: () {},
                child: SizedBox(
                  height: 180,
                  width: double.infinity,
                  child: Icon(Icons.touch_app_outlined, size: 48, color: cs.primary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
