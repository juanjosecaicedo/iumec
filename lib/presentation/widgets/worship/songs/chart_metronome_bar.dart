import 'package:material_ui/material_ui.dart';
import '../../../../domain/entities/worship_song.dart';
import '../../../providers/metronome_provider.dart';
import '../../metronome/metronome_beat_dots.dart';
import '../../metronome/metronome_play_button.dart';

/// The song's metronome, above the chart's bottom bar, when the song has a
/// tempo: its BPM and time signature, the beats while it plays, and play/stop.
class ChartMetronomeBar extends StatefulWidget {
  final WorshipSong song;
  final MetronomeProvider metronome;

  const ChartMetronomeBar({super.key, required this.song, required this.metronome});

  @override
  State<ChartMetronomeBar> createState() => _ChartMetronomeBarState();
}

class _ChartMetronomeBarState extends State<ChartMetronomeBar> {
  @override
  void initState() {
    super.initState();
    _apply();
  }

  @override
  void didUpdateWidget(ChartMetronomeBar old) {
    super.didUpdateWidget(old);
    if (old.song.tempo != widget.song.tempo ||
        old.song.timeSignature != widget.song.timeSignature) {
      _apply();
    }
  }

  /// The song's tempo and time signature; after the frame, as this runs while building.
  void _apply() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    widget.metronome.useSong(
      tempo: widget.song.tempo,
      timeSignature: widget.song.timeSignature,
    );
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final m = widget.metronome;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border(top: BorderSide(color: cs.outlineVariant)),
      ),
      child: ListenableBuilder(
        listenable: m,
        builder: (context, _) => Row(
          children: [
            Icon(Icons.av_timer, size: 20, color: cs.onSurfaceVariant),
            const SizedBox(width: 8),
            Text(
              '${m.settings.bpm} BPM · ${m.settings.meter}',
              style: TextStyle(fontWeight: FontWeight.w600, color: cs.onSurface),
            ),
            const SizedBox(width: 12),
            Expanded(child: MetronomeBeatDots(provider: m)),
            MetronomePlayButton(provider: m, size: 40),
          ],
        ),
      ),
    );
  }
}
