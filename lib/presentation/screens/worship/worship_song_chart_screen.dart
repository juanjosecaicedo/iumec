import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../providers/metronome_provider.dart';
import '../../providers/worship_chart_provider.dart';
import '../../widgets/worship/common/worship_responsive.dart';
import '../../widgets/worship/songs/chart_app_bar.dart';
import '../../widgets/worship/songs/chart_content.dart';
import '../../widgets/worship/songs/chart_files_sheet.dart';
import '../../widgets/worship/songs/chart_footer.dart';
import '../../widgets/worship/songs/chart_playback.dart';
import '../../widgets/worship/songs/chart_settings_sheet.dart';

/// A song's chart with the member's own settings.
class WorshipSongChartScreen extends StatefulWidget {
  final int songId;

  /// Set when opened from a plan's setlist, so the plan's key is used.
  final String? planKey;

  /// False when opened from the shared library (skips private files request).
  final bool isOwn;

  /// Only for tests; the app builds one of each per screen.
  final WorshipChartProvider? provider;
  final MetronomeProvider? metronome;

  const WorshipSongChartScreen({
    super.key,
    required this.songId,
    this.planKey,
    this.isOwn = true,
    this.provider,
    this.metronome,
  });

  @override
  State<WorshipSongChartScreen> createState() => _WorshipSongChartScreenState();
}

class _WorshipSongChartScreenState extends State<WorshipSongChartScreen> {
  late final WorshipChartProvider _provider =
      widget.provider ?? sl<WorshipChartProvider>();
  late final _playback = ChartPlayback(metronome: widget.metronome);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load() async {
    await _provider.load(
      widget.songId,
      planKey: widget.planKey,
      isOwn: widget.isOwn,
    );
    final speed = _provider.chart?.autoscrollSpeed;
    if (mounted && speed != null) _playback.scroller.speed = speed;
  }

  @override
  void dispose() {
    _playback.dispose();
    if (widget.provider == null) _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Consumer<WorshipChartProvider>(
        builder: (context, p, _) => WorshipScaffold(
          maxWidth: WorshipWidths.reading,
          appBar: ChartAppBar(
            chart: p.chart,
            files: p.files,
            onFiles: () => openChartFiles(context, p),
          ),
          body: ChartContent(
            provider: p,
            controller: _playback.scroll,
            scroller: _playback.scroller,
            onRetry: _load,
          ),
          bottomNavigationBar: p.chart == null
              ? null
              : ChartFooter(
                  provider: p,
                  playback: _playback,
                  onSettings: () => showChartSettingsSheet(context, p),
                ),
        ),
      ),
    );
  }
}
