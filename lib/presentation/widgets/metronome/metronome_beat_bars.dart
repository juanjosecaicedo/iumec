import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/metronome/metronome_engine.dart';
import '../../providers/metronome_provider.dart';
import 'metronome_beat_bar.dart';

/// The beats of the bar side by side. Tap a beat to change its emphasis.
class MetronomeBeatBars extends StatelessWidget {
  final MetronomeProvider provider;

  /// False in compact places (a song's chart), where beats only show.
  final bool editable;

  const MetronomeBeatBars({
    super.key,
    required this.provider,
    this.editable = true,
  });

  @override
  Widget build(BuildContext context) {
    final s = provider.settings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ValueListenableBuilder<MetronomeTick?>(
            valueListenable: provider.tick,
            builder: (context, tick, _) => Row(
              children: [
                for (var i = 0; i < s.beats; i++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: s.beats > 8 ? 2 : 5),
                      child: MetronomeBeatBar(
                        accent: s.accents[i],
                        active: tick?.beat == i,
                        subdivision: s.beats > 8 ? 1 : s.subdivision,
                        activeSub: tick?.beat == i ? tick?.sub : null,
                        onTap: editable ? () => provider.toggleAccent(i) : null,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (editable) ...[
          const SizedBox(height: 8),
          Text(
            context.tr('Toca un pulso para cambiar su énfasis'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
