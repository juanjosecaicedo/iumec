import 'package:material_ui/material_ui.dart';
import '../../../providers/worship_chart_provider.dart';
import 'chart_bottom_bar.dart';
import 'chart_metronome_bar.dart';
import 'chart_playback.dart';

/// Below the chart: the song's metronome (when it has a tempo) and the bottom bar.
class ChartFooter extends StatelessWidget {
  final WorshipChartProvider provider;
  final ChartPlayback playback;
  final VoidCallback onSettings;

  const ChartFooter({
    super.key,
    required this.provider,
    required this.playback,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    final song = provider.song;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (song != null && song.tempo != null)
          ChartMetronomeBar(song: song, metronome: playback.metronome),
        ChartBottomBar(
          chart: provider.chart!,
          scroller: playback.scroller,
          onSettings: onSettings,
        ),
      ],
    );
  }
}
