import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../providers/worship_chart_provider.dart';
import '../../prayer_requests/prayer_empty_error_view.dart';
import 'chart_audio_player.dart';
import 'chart_autoscroller.dart';
import 'chart_body.dart';
import 'chart_description_card.dart';
import 'chart_header.dart';
import 'chart_speed_bar.dart';

/// What sits between the AppBar and the bottom bar of a chart.
class ChartContent extends StatelessWidget {
  final WorshipChartProvider provider;
  final ScrollController controller;
  final ChartAutoScroller scroller;
  final VoidCallback onRetry;

  const ChartContent({
    super.key,
    required this.provider,
    required this.controller,
    required this.scroller,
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
    return Column(
      children: [
        ChartHeader(song: provider.song),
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
          child: ChartBody(chart: chart, controller: controller),
        ),
      ],
    );
  }
}
