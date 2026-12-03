import 'package:material_ui/material_ui.dart';
import '../../../core/metronome/metronome_engine.dart';
import '../../../domain/entities/metronome_settings.dart';
import '../../providers/metronome_provider.dart';

/// The beats as small dots: bigger for strong beats, green for the one sounding.
class MetronomeBeatDots extends StatelessWidget {
  final MetronomeProvider provider;

  const MetronomeBeatDots({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final accents = provider.settings.accents;
    return ValueListenableBuilder<MetronomeTick?>(
      valueListenable: provider.tick,
      builder: (context, tick, _) => Wrap(
        spacing: 6,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (var i = 0; i < accents.length; i++)
            Container(
              width: accents[i] == BeatAccent.strong ? 12 : 9,
              height: accents[i] == BeatAccent.strong ? 12 : 9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tick?.beat == i
                    ? cs.primary
                    : accents[i] == BeatAccent.mute
                    ? null
                    : cs.outlineVariant,
                border: accents[i] == BeatAccent.mute
                    ? Border.all(color: cs.outlineVariant)
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}
