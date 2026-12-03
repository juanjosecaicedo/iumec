import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/chart_blocks.dart';
import '../../../../core/utils/chart_sections.dart';
import '../../../../core/utils/chordpro_parser.dart';
import '../../../providers/worship_chart_provider.dart';
import '../../prayer_requests/prayer_empty_error_view.dart';
import 'chart_audio_player.dart';
import 'chart_body.dart';
import 'chart_description_card.dart';
import 'chart_header.dart';
import 'chart_playback.dart';
import 'chart_speed_bar.dart';
import 'chart_structure_bar.dart';

/// What sits between the AppBar and the bottom bar of a chart.
class ChartContent extends StatelessWidget {
  final WorshipChartProvider provider;
  final ChartPlayback playback;
  final VoidCallback onRetry;

  const ChartContent({
    super.key,
    required this.provider,
    required this.playback,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final chart = provider.chart;
    if (provider.loading && chart == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (chart == null) {
      return PrayerEmptyOrErrorView(
        icon: Icons.error_outline,
        title: context.tr('No se pudo cargar'),
        subtitle: context.tr(
          provider.error ?? 'No se pudo cargar la partitura.',
        ),
        actionLabel: 'Reintentar',
        onAction: onRetry,
      );
    }
    final audio = provider.files.where((f) => f.isAudio && f.url != null);
    final scroller = playback.scroller;
    final blocks = chartBlocks(
      expandRepeatedSections(ChordProParser.parse(chart.content)),
    );
    return Column(
      children: [
        ChartHeader(song: provider.song),
        ChartStructureBar(
          parts: [
            for (final b in blocks)
              if (b.title != null)
                (b.title!, chart.sectionAt(b.part, b.title!)?.repeat ?? 1),
          ],
          tracker: playback.parts,
        ),
        if (chart.showDetails && (chart.description ?? '').trim().isNotEmpty)
          ChartDescriptionCard(text: chart.description!.trim()),
        if (audio.isNotEmpty) ChartAudioPlayer(file: audio.first),
        ValueListenableBuilder<bool>(
          valueListenable: scroller.running,
          builder: (_, on, _) => on
              ? ChartSpeedBar(
                  scroller: scroller,
                  onSaved: provider.setAutoscrollSpeed,
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: ChartBody(chart: chart, blocks: blocks, parts: playback.parts),
        ),
      ],
    );
  }
}
