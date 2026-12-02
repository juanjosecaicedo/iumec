import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../providers/worship_chart_provider.dart';
import '../../widgets/worship/songs/chart_app_bar.dart';
import '../../widgets/worship/songs/chart_autoscroller.dart';
import '../../widgets/worship/songs/chart_bottom_bar.dart';
import '../../widgets/worship/songs/chart_content.dart';
import '../../widgets/worship/songs/chart_files_sheet.dart';
import '../../widgets/worship/songs/chart_settings_sheet.dart';

/// A song's chart with the member's own settings.
class WorshipSongChartScreen extends StatefulWidget {
  final int songId;

  /// Set when opened from a plan's setlist, so the plan's key is used.
  final String? planKey;

  /// False when opened from the shared library (skips private files request).
  final bool isOwn;

  /// Only for tests; the app builds one provider per screen.
  final WorshipChartProvider? provider;

  const WorshipSongChartScreen({
    super.key,
    required this.songId,
    this.planKey,
    this.isOwn = true,
    this.provider,
  });

  @override
  State<WorshipSongChartScreen> createState() => _WorshipSongChartScreenState();
}

class _WorshipSongChartScreenState extends State<WorshipSongChartScreen> {
  late final WorshipChartProvider _provider =
      widget.provider ?? sl<WorshipChartProvider>();
  final _scroll = ScrollController();
  late final ChartAutoScroller _scroller = ChartAutoScroller(_scroll);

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
    if (!mounted) return;
    final speed = _provider.chart?.autoscrollSpeed;
    if (speed != null) _scroller.speed = speed;
  }

  @override
  void dispose() {
    _scroller.dispose();
    _scroll.dispose();
    if (widget.provider == null) _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Consumer<WorshipChartProvider>(
        builder: (context, p, _) => Scaffold(
          appBar: ChartAppBar(
            chart: p.chart,
            files: p.files,
            onFiles: () => showChartFilesSheet(context, p.files),
          ),
          body: ChartContent(
            provider: p,
            controller: _scroll,
            scroller: _scroller,
            onRetry: _load,
          ),
          bottomNavigationBar: p.chart == null
              ? null
              : ChartBottomBar(
                  chart: p.chart!,
                  scroller: _scroller,
                  onSettings: () => showChartSettingsSheet(context, p),
                ),
        ),
      ),
    );
  }
}
