import 'package:material_ui/material_ui.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/metronome_provider.dart';
import 'metronome_meter_sheet.dart';
import 'metronome_play_button.dart';
import 'metronome_practice_sheet.dart';
import 'metronome_tap_sheet.dart';

/// Bottom row: time signature, play/stop, tap tempo and practice timer.
class MetronomeControls extends StatelessWidget {
  final MetronomeProvider provider;

  const MetronomeControls({super.key, required this.provider});

  String _clock(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final p = provider;
    final timer = p.remaining ?? p.practice;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _Labeled(
          label: p.settings.meter,
          tooltip: context.tr('Compás'),
          icon: Icons.music_note_outlined,
          onTap: () => showMetronomeMeterSheet(context, p),
        ),
        _Labeled(
          label: context.tr('Tap'),
          tooltip: context.tr('Toca para marcar el tempo'),
          icon: Icons.touch_app_outlined,
          onTap: () => showMetronomeTapSheet(context, p),
        ),
        MetronomePlayButton(provider: p),
        _Labeled(
          label: timer == null ? context.tr('Tiempo') : _clock(timer),
          tooltip: context.tr('Práctica por tiempo'),
          icon: Icons.timer_outlined,
          active: timer != null,
          onTap: () => showMetronomePracticeSheet(context, p),
        ),
      ],
    );
  }
}

class _Labeled extends StatelessWidget {
  final String label;
  final String tooltip;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _Labeled({
    required this.label,
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = active ? cs.primary : cs.onSurfaceVariant;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 2),
              Text(label, style: TextStyle(fontSize: 12, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
