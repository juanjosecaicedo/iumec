import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_verse_submit_provider.dart';

/// The chosen video: name, length, size and the upload's progress.
class VideoDraftTile extends StatelessWidget {
  const VideoDraftTile({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final p = context.watch<DailyVerseSubmitProvider>();
    final file = p.picked;
    final progress = p.uploadProgress;
    final parts = <String>[
      if (file?.durationSeconds != null) _clock(file!.durationSeconds!),
      if (file != null) '${(file.sizeBytes / (1024 * 1024)).toStringAsFixed(0)} MB',
      if (p.uploading) context.tr('subiendo {n} %').replaceAll('{n}', '${((progress ?? 0) * 100).round()}')
      else if (file != null && p.draft.video != null) context.tr('listo')
      else if (file == null) context.tr('ya enviado'),
    ];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        Container(
          width: 44,
          height: 64,
          decoration: BoxDecoration(color: cs.inverseSurface, borderRadius: BorderRadius.circular(8)),
          child: Icon(Icons.play_arrow_rounded, color: cs.onInverseSurface),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(file?.name ?? context.tr('Video actual'), maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(parts.join(' · '), style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            if (p.uploading) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(value: progress, minHeight: 6, semanticsLabel: context.tr('Progreso de la subida')),
              ),
            ],
          ]),
        ),
        // The server keeps the video it has until a new one replaces it.
        if (file != null)
          IconButton(
          tooltip: context.tr('Quitar video'),
          onPressed: p.uploading ? null : p.removeVideo,
          icon: Icon(Icons.close, size: 18, color: cs.onSurfaceVariant),
        ),
      ]),
    );
  }

  String _clock(int seconds) => '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}
