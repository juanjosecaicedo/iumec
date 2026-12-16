import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/l10n/app_strings.dart';
import '../../providers/daily_verse_submit_provider.dart';
import 'field_issue_text.dart';
import 'section_card.dart';
import 'video_draft_tile.dart';
import 'video_picking.dart';

/// Step 1 · The short vertical video: record it or pick it, then it uploads.
class VideoSectionCard extends StatelessWidget {
  const VideoSectionCard({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<DailyVerseSubmitProvider>();
    final c = p.config;
    final limits = context.tr('Máximo {s} s · {mb} MB · {formats}')
        .replaceAll('{s}', '${c.videoMaxDurationSeconds}')
        .replaceAll('{mb}', '${c.videoMaxSizeMb}')
        .replaceAll('{formats}', c.videoAllowedFormats.join(', '));
    Future<void> pick(bool record) async {
      final file = await pickDailyVerseVideo(record: record, maxSeconds: c.videoMaxDurationSeconds);
      if (file != null) await p.useVideo(file);
    }

    final issue = p.videoIssue ?? p.issues['video_path'] ?? p.issues['video_size_bytes'] ?? p.issues['video_duration_seconds'];
    return SectionCard(
      title: context.tr('Video corto vertical'),
      subtitle: limits,
      children: [
        Row(children: [
          if (canRecordVideo) ...[
            Expanded(child: _PickButton(icon: Icons.videocam_outlined, label: context.tr('Grabar'), onTap: p.uploading ? null : () => pick(true))),
            const SizedBox(width: 10),
          ],
          Expanded(child: _PickButton(icon: Icons.video_library_outlined, label: context.tr('Galería'), onTap: p.uploading ? null : () => pick(false))),
        ]),
        if (p.picked != null || p.draft.hasExistingVideo) ...[const SizedBox(height: 12), const VideoDraftTile()],
        FieldIssueText(issue: issue),
        const SizedBox(height: 10),
        Text(
          context.tr(c.videoRequired ? 'El video es obligatorio.' : 'El video es opcional.'),
          style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _PickButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _PickButton({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(88),
        side: BorderSide(color: cs.outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: onTap,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 24, color: cs.onSurface),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: cs.onSurface)),
      ]),
    );
  }
}
