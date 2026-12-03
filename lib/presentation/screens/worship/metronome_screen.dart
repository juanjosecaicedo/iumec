import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/services/screen_awake.dart';
import '../../providers/metronome_provider.dart';
import '../../widgets/metronome/metronome_beat_bars.dart';
import '../../widgets/metronome/metronome_controls.dart';
import '../../widgets/metronome/metronome_layout.dart';
import '../../widgets/metronome/metronome_sound_menu.dart';
import '../../widgets/metronome/metronome_tempo_control.dart';
import '../../widgets/worship/common/worship_responsive.dart';

/// A metronome like the stand-alone apps: beats with emphasis, tempo, time
/// signature and subdivisions, tap tempo and a practice timer. Its settings are
/// kept on the device, and the screen stays on while it plays.
class MetronomeScreen extends StatefulWidget {
  /// Only for tests; the app builds one provider per screen.
  final MetronomeProvider? provider;

  const MetronomeScreen({super.key, this.provider});

  @override
  State<MetronomeScreen> createState() => _MetronomeScreenState();
}

class _MetronomeScreenState extends State<MetronomeScreen> {
  late final MetronomeProvider _p = widget.provider ?? sl<MetronomeProvider>();
  late final _awake = ScreenAwake([_p.playing]);

  @override
  void initState() {
    super.initState();
    if (widget.provider == null) _p.loadSaved();
  }

  @override
  void dispose() {
    _awake.dispose();
    if (widget.provider == null) _p.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _p,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Text(context.tr('Metrónomo')),
          actions: [MetronomeSoundMenu(provider: _p)],
        ),
        body: SafeArea(
          child: WorshipResponsiveBody(
            maxWidth: 1000,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: MetronomeLayout(
                beats: MetronomeBeatBars(provider: _p),
                tempo: MetronomeTempoControl(provider: _p),
                controls: MetronomeControls(provider: _p),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
