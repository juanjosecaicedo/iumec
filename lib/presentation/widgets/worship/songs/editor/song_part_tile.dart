import 'package:material_ui/material_ui.dart';
import '../../../../../core/l10n/app_strings.dart';
import '../../../../../domain/entities/worship_song.dart';

/// One part of the order: drag handle, name and the ×N stepper.
class SongPartTile extends StatelessWidget {
  final int index;
  final WorshipSongPart part;
  final ValueChanged<int> onRepeat;
  final VoidCallback onRemove;

  const SongPartTile({
    super.key,
    required this.index,
    required this.part,
    required this.onRepeat,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Dismissible(
      key: ObjectKey(part),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: cs.errorContainer,
        child: Icon(Icons.delete_outline, color: cs.onErrorContainer),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: cs.surface,
          border: Border.all(color: cs.outlineVariant),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            ReorderableDragStartListener(
              index: index,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Icon(Icons.drag_indicator, color: cs.onSurfaceVariant),
              ),
            ),
            Expanded(
              child: Text(
                part.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            IconButton(
              tooltip: context.tr('Menos repeticiones'),
              onPressed: part.repeat > 1
                  ? () => onRepeat(part.repeat - 1)
                  : null,
              icon: const Icon(Icons.remove),
            ),
            Text(
              '×${part.repeat}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            IconButton(
              tooltip: context.tr('Más repeticiones'),
              onPressed: part.repeat < 10
                  ? () => onRepeat(part.repeat + 1)
                  : null,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ),
    );
  }
}
