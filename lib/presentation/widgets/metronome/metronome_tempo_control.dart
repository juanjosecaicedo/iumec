import 'package:material_ui/material_ui.dart';
import '../../../core/metronome/metronome_tempo.dart';
import '../../../domain/entities/metronome_settings.dart';
import '../../providers/metronome_provider.dart';
import 'metronome_step_button.dart';

/// BPM: − and + (hold to repeat), the number, a slider and the tempo's name.
class MetronomeTempoControl extends StatelessWidget {
  final MetronomeProvider provider;

  const MetronomeTempoControl({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bpm = provider.settings.bpm;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'BPM',
          style: TextStyle(fontSize: 12, letterSpacing: 1.2, color: cs.onSurfaceVariant),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            MetronomeStepButton(icon: Icons.remove, onStep: () => provider.nudge(-1)),
            SizedBox(
              width: 140,
              child: Text(
                '$bpm',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w300,
                  color: cs.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            MetronomeStepButton(icon: Icons.add, onStep: () => provider.nudge(1)),
          ],
        ),
        Slider(
          value: bpm.toDouble(),
          min: MetronomeSettings.minBpm.toDouble(),
          max: MetronomeSettings.maxBpm.toDouble(),
          onChanged: (v) => provider.setBpm(v.round()),
        ),
        Text(tempoName(bpm), style: TextStyle(color: cs.onSurfaceVariant)),
      ],
    );
  }
}
