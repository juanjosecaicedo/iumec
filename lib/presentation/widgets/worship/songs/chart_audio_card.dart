import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';

/// Card of the reference audio: dark round play button, name, thin progress
/// bar and, once known, the duration.
class ChartAudioCard extends StatelessWidget {
  final String name;
  final bool playing;
  final bool failed;
  final double progress;
  final Duration? duration;
  final VoidCallback? onToggle;

  const ChartAudioCard({
    super.key,
    required this.name,
    required this.playing,
    required this.failed,
    required this.progress,
    required this.onToggle,
    this.duration,
  });

  String _clock(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(
        children: [
          IconButton.filled(
            tooltip: context.tr(
              playing ? 'Pausar audio' : 'Reproducir audio',
            ),
            onPressed: onToggle,
            style: IconButton.styleFrom(
              fixedSize: const Size(40, 40),
              backgroundColor: cs.onSurface,
              foregroundColor: cs.surface,
            ),
            icon: Icon(
              failed
                  ? Icons.refresh
                  : (playing ? Icons.pause : Icons.play_arrow),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  failed ? context.tr('No se pudo reproducir') : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    height: 20 / 14,
                  ),
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  minHeight: 4,
                  borderRadius: BorderRadius.circular(2),
                  backgroundColor: cs.surfaceContainer,
                  color: cs.primary,
                ),
              ],
            ),
          ),
          if (duration != null) ...[
            const SizedBox(width: 12),
            Text(
              _clock(duration!),
              style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}
