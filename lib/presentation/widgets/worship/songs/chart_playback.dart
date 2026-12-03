import 'package:material_ui/material_ui.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/screen_awake.dart';
import '../../../providers/metronome_provider.dart';
import 'chart_autoscroller.dart';
import 'chart_parts.dart';

/// What plays on a song's chart: its scroll (and autoscroll) and the song's
/// metronome. While either one runs, the screen stays on.
class ChartPlayback {
  final ScrollController scroll;
  final ChartAutoScroller scroller;

  /// The section cards: which one is being read, and jumping to one.
  final ChartParts parts;
  final MetronomeProvider metronome;
  final bool _ownsMetronome;
  late final ScreenAwake _awake;

  /// [metronome] is for tests; the app builds one per chart.
  factory ChartPlayback({MetronomeProvider? metronome}) =>
      ChartPlayback._(ScrollController(), metronome);

  ChartPlayback._(this.scroll, MetronomeProvider? metronome)
    : scroller = ChartAutoScroller(scroll),
      parts = ChartParts(scroll),
      metronome = metronome ?? sl<MetronomeProvider>(),
      _ownsMetronome = metronome == null {
    _awake = ScreenAwake([scroller.running, this.metronome.playing]);
  }

  void dispose() {
    _awake.dispose();
    parts.dispose();
    scroller.dispose();
    scroll.dispose();
    if (_ownsMetronome) metronome.dispose();
  }
}
