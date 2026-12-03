import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/metronome_provider.dart';

/// The main button: play or stop the metronome.
class MetronomePlayButton extends StatelessWidget {
  final MetronomeProvider provider;
  final double size;

  const MetronomePlayButton({super.key, required this.provider, this.size = 72});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ValueListenableBuilder<bool>(
      valueListenable: provider.playing,
      builder: (context, on, _) => SizedBox.square(
        dimension: size,
        child: IconButton.filled(
          tooltip: context.tr(on ? 'Detener' : 'Iniciar'),
          onPressed: provider.toggle,
          iconSize: size * 0.5,
          style: IconButton.styleFrom(
            backgroundColor: cs.primaryContainer,
            foregroundColor: cs.onPrimaryContainer,
          ),
          icon: Icon(on ? Icons.stop_rounded : Icons.play_arrow_rounded),
        ),
      ),
    );
  }
}
