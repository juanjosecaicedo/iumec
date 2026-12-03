import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../domain/entities/metronome_settings.dart';
import '../../providers/metronome_provider.dart';

/// Picks the click sound; the current one is checked.
class MetronomeSoundMenu extends StatelessWidget {
  final MetronomeProvider provider;

  const MetronomeSoundMenu({super.key, required this.provider});

  static String label(MetronomeSound s) => switch (s) {
    MetronomeSound.beep => 'Pitido',
    MetronomeSound.wood => 'Madera',
    MetronomeSound.click => 'Clic',
  };

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<MetronomeSound>(
      tooltip: context.tr('Sonido'),
      icon: const Icon(Icons.graphic_eq),
      onSelected: provider.setSound,
      itemBuilder: (context) => [
        for (final s in MetronomeSound.values)
          CheckedPopupMenuItem(
            value: s,
            checked: provider.settings.sound == s,
            child: Text(context.tr(label(s))),
          ),
      ],
    );
  }
}
