import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_setlist_item.dart';
import '../../../screens/worship/worship_song_chart_screen.dart';
import '../common/worship_key_chip.dart';
import 'setlist_item_subtitle.dart';

/// One numbered line of the setlist; songs open their chart in the plan's key.
class PlanSetlistRow extends StatelessWidget {
  final int index;
  final WorshipSetlistItem item;

  /// Set when the member may edit moments: shows the pencil.
  final VoidCallback? onEdit;
  const PlanSetlistRow({
    super.key,
    required this.index,
    required this.item,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final songId = item.songId;
    return InkWell(
      onTap: item.isSong && songId != null
          ? () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    WorshipSongChartScreen(songId: songId, planKey: item.key),
              ),
            )
          : null,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: cs.outlineVariant)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '$index',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    setlistItemSubtitle(context, item),
                    style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            if (item.isSong && item.key != null) ...[
              const SizedBox(width: 8),
              WorshipKeyChip(item.key!, highlighted: item.keyOverridden),
            ],
            if (!item.isSong && onEdit != null)
              IconButton(
                tooltip: context.tr('Editar momento'),
                onPressed: onEdit,
                icon: Icon(Icons.edit_outlined, color: cs.onSurfaceVariant),
              ),
          ],
        ),
      ),
    );
  }
}
